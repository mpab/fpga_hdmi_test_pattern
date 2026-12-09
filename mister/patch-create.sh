#!/usr/bin/env bash

rm -rf "./mister/patch/top.sv.patch"
diff -d "./out/Template_MiSTer/Template.sv" "./mister/patch/ref-Template.sv" > "./mister/patch/top.sv.patch"
