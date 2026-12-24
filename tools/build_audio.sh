#!/bin/sh
# Cuts, levels and compresses audio/originals/ into the .ogg files the game plays.
# Needs ffmpeg with libvorbis. The times below belong to the current originals.
set -eu
cd "$(dirname "$0")/../audio"

# enc <source> <name> <channels> <filters>
enc() {
  ffmpeg -v error -y -i "originals/$1" -map_metadata -1 -af "$4" -ac "$3" -ar 44100 -c:a libvorbis -q:a 3 "$2.ogg"
}
# cut <start> <length>: that piece, with soft edges so it does not click
cut() {
  fade_out=$(awk "BEGIN { print $2 - 0.04 }")
  echo "atrim=start=$1:duration=$2,asetpts=PTS-STARTPTS,afade=t=in:d=0.003,afade=t=out:st=$fade_out:d=0.04"
}

# The player's steps: recordings of several steps, looped while moving. The walk is
# kept whole; the run only loses its quiet start and end.
enc player_step.wav player_step 1 "volume=6.9dB"
enc player_run.wav  player_run  1 "atrim=start=1.1:end=6.1,asetpts=PTS-STARTPTS,volume=-6dB"
# Looped while the brush is on something.
enc paint.wav paint 1 "volume=-6dB"
# The Giant's step: the same recording, slower and deeper.
enc giant_step.wav  giant_step  1 "$(cut 0.175 0.25),asetrate=48000*0.5,aresample=44100,lowpass=f=1800,volume=26dB,alimiter=limit=0.89:level=false"
# One call out of the thirteen in the recording.
enc giant_alert.wav  giant_alert  1 "$(cut 6.82 0.45)"
enc giant_attack.wav giant_attack 1 "$(cut 0.125 0.9),volume=8dB"
enc beacon.wav    beacon    2 "$(cut 0 1.0)"
enc door_open.wav door_open 2 "$(cut 0 2.6)"
enc ambience.wav  ambience  2 anull
enc escaped.mp3   escaped   2 anull
