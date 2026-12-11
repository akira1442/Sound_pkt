#! /bin/bash

# Création de l'environnement python
#env.sh music > log.txt

# Usage
[ $# -lt 1 ] && echo "Usage: $0 <'Artiste - Musique' {titre, album}> | <url>" && exit 1

PARAM=$1

#1. L'utilisateur envoie un lien
if echo "$PARAM" | grep -q "^https://open.spotify.com"; then
    spotdl --audio youtube-music --format flac $PARAM &
    PID=$(echo $!)

#2. L'utilisateur envoie un nom d'Artiste et de Musique
elif [[ ! "$PARAM" =~ "^.+[[:space:]]-[[:space:]].+$" ]] && [ $# -eq 1 ]; then
    spotdl download "$PARAM" &
    PID=$(echo $!)
fi

#3. L'utilisateur veux télécharger un album ('Artiste - Album')
elif [[ ! "$PARAM" =~ "^.+[[:space:]]-[[:space:]].+$" ]] && [ $# -eq 2 ]; then
    
    album=$(echo $PARAM | cut -d - -f 2)

    python3 -c'
    import sys
    from ytmusicapi import YTmusic

    album = sys.argv[1]
    ytmusic = YTmusic()

    dict = ytmusic.get_album(album)
    url = dict["audioPlaylistId"]
    print(url)
    ' "$album"
fi

wait $PID
res=$(echo $?)

for song in ls *.flac; do
    album=$(ffprobe -v quiet -show_entries format_tags=album -of default=nw=1:nk=1 "$song")
    [ ! -d $album ] && mkdir $album
    mv $song $album/
done

# if [ $res -eq 0 ]; then
    # song=$(ls | grep -m 1 '\.flac$')
    # album=$(ffprobe -v quiet -show_entries format_tags=album -of default=nw=1:nk=1 "$song")
    # mkdir $album
    # ls | ffprobe -v quiet -show_format $song | mv *.flac $album/
# fi


exit 0