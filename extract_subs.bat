@echo off
setlocal enabledelayedexpansion

for %%f in (*.avi *.mkv *.mp4) do (
	set /a sub_index=0
	for /f "usebackq tokens=*" %%d in (`ffprobe -v error -select_streams s -show_entries stream^=codec_name -of default^=noprint_wrappers^=1:nokey^=1 "%%f" 2^>nul`) do (
		set "out_codec=%%d"
		if /i "%%d" == "ssa" ( 
			set "out_codec=ass"
			set "ext=.ass"
		)
		if /i "%%d" == "hdmv_pgs_subtitle" (
			set "out_codec=ass"
			set "ext=.sup"
		)
		if /i "%%d" == "mov_text" (
			set "out_codec=subrip"
			set "ext=.srt"
		)
		if /i "%%d" == "webvtt" ( set "ext=.vtt" )
		if /i "%%d" == "microdvd" ( set "ext=.sub" )
		if /i "%%d" == "dvd_subtitle" ( set "ext=.sub" )

		if !sub_index! neq 0 ( set "out_file=%%~nf_!sub_index!!ext!" ) else ( set "out_file=%%~nf!ext!" )

		ffmpeg -y -i "$f" -map 0:s:0 -map_metadata:s:s:0 0:s -c:s:0 "!out_codec!" "!out_file!"
        echo Extracted subtitle from %%f to !out_file!
		set /a sub_index+=1
	)
)

pause
