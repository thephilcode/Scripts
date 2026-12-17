#!/usr/bin/env bash
# extract_subs.sh - extract subtitles from video files in a directory
set -u

# TODO: Test implementation of extraction of multiple subtitles with dynamic naming
for f in *.avi *.mkv *.mp4; do
    sub_index=0
    while IFS= read -r codec; do
        out_codec="$codec"
        case "$codec" in
            ssa|ass) ext=".ass" && out_codec="ass" ;;
            subrip|srt|mov_text) ext=".srt" && out_codec="subrip" ;;
            hdmv_pgs_subtitle) ext=".sup" && out_codec="copy" ;;
            webvtt) ext=".vtt" ;;
            microdvd|dvd_subtitle) ext=".sub" && out_codec="copy" ;;
            *) echo "Unknown subtitle codec: $codec" && continue ;;
        esac
        [ ! $sub_index -eq 0 ] && out_file="${f%.*}_${sub_index}${ext}" || out_file="${f%.*}${ext}"
        sub_index=$((sub_index + 1))
        ffmpeg -y -i "$f" -map 0:s:0 -map_metadata:s:s:0 0:s -c:s:0 "$out_codec" "$out_file" && echo "Extracted subtitle from $f to $out_file"
    done < <(ffprobe -v error -select_streams s -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$f")
done