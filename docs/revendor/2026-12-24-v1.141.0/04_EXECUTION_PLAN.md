# Execution plan: LibKa0s v1.140.1 -> v1.141.0

No adoption. The re-vendor commit (`PRR-LK`) is the whole run: both payloads copied whole from the tag,
the prune (362 undeclared sound files, 8 Forever files), the provenance line. After the prune the payload
is byte-identical to the v1.140.1 tree, so the commit's only payload-side change is the provenance line.
