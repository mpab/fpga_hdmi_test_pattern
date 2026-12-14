set env_tcl "[file dirname [file dirname [info script]]]/.env/env.tcl"
source $env_tcl

set fh [open $env_tcl]
set lines [split [read $fh] "\n"]
close $fh;
foreach line $lines {
  set VAR [lindex [regexp -all -inline {\S+} ${line}] 1]
  if {$VAR eq ""} { continue }
  eval puts \"$VAR \$$VAR\"
}
