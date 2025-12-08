date "+Compiled: %Y/%m/%d %H:%M:%S" > version.txt
rm ../builds/kalamansi.love
zip -9 -r -x\.git/* ../builds/kalamansi.love .
