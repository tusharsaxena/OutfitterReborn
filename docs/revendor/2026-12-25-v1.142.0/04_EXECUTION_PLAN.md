# Execution plan: LibKa0s v1.141.0 -> v1.142.0

No adoption. The re-vendor commit (`PRR2-LK`) is the whole run: both payloads copied whole from the tag,
the prune (`tools/prune-icons.lua` at the tag: icons all kept, 362 undeclared sound files and 8 Forever
files removed), the provenance line rolled. The commit's payload change is the eight moved files listed
in 01_DELTA.md.
