#!/usr/bin/env sh

rm -rf "./mister/hdl/top.sv.patch"
diff -d "./out/Template_MiSTer/Template.sv" "./mister/hdl/reference-top.sv" > "./mister/hdl/top.sv.patch"
