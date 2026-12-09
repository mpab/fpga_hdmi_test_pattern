#!/usr/bin/env bash

rm -rf "./out/mister/top.sv"
cp "./out/Template_MiSTer/Template.sv" "./out/mister/top.sv"

cp "./mister/patch/top.sv.patch" "./out/mister/."

if [ "$DISTRO_NAME" = "MINGW64_NT" ]; then
	# mitigates 'Reversed (or previously applied) patch detected!  Assume -R? [n] n'
	# patch gets confused by mixed line-endings on msys
	dos2unix "./out/mister/top.sv.patch"
fi
patch "./out/mister/top.sv" "./out/mister/top.sv.patch"
