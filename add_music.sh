#!/usr/bin/env bash
# Legt einen Song unter das Reel: leise unter dem Voice-Over, ab dem Endergebnis voll da.
# Nutzung:  ./add_music.sh song.mp3 [startsekunde_im_song] [ausgabe.mp4]
#   startsekunde_im_song: ab welcher Stelle des Songs es losgehen soll (z. B. 42.5 = kurz vor dem Drop/Hook)
set -euo pipefail
SONG="${1:?Bitte Song-Datei angeben}"
START="${2:-0}"
OUT="${3:-barber_reel_mit_musik.mp4}"
VIDEO="$(dirname "$0")/barber_reel_v2_ohne_musik.mp4"

UNDER=0.16      # Musiklautstärke unter dem Voice-Over (~ -16 dB)
INTRO=0.30      # Musiklautstärke im zensierten Intro
SWELL=15.3      # Schnitt aufs Endergebnis -> Musik kommt nach vorne
FULL=0.85

ffmpeg -y -i "$VIDEO" -ss "$START" -i "$SONG" -filter_complex "
[1:a]aresample=48000,atrim=0:21.3,asetpts=PTS-STARTPTS,
volume='if(lt(t,2.4),$INTRO,if(lt(t,$SWELL-1.5),$UNDER,if(lt(t,$SWELL),$UNDER+($FULL-$UNDER)*0.35*(t-($SWELL-1.5))/1.5,if(lt(t,15.9),$UNDER+($FULL-$UNDER)*(0.35+0.65*(t-$SWELL)/0.6),$FULL))))':eval=frame,
afade=t=in:d=0.4,afade=t=out:st=20.3:d=1.0[m];
[0:a]asplit[vo][sc];
[m][sc]sidechaincompress=threshold=0.05:ratio=3:attack=15:release=350[md];
[vo][md]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89[a]" \
  -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 256k -movflags +faststart "$OUT"
echo "Fertig: $OUT"
