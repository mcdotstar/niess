# ECDC stream bindings for BIFROST

`bindings.yaml` is a verbatim copy of the file of the same name in ECDC's
`bifrost-nexus-config` repository. ECDC compiles it, with its `instrument.yaml`, into
the NeXus template the real instrument's filewriter uses. It says which Kafka topic and
source fill each log.

| | |
|---|---|
| repository | `git@gitlab.esss.lu.se:ecdc/ess-nexus-configs/bifrost-nexus-config.git` |
| commit | `fea493c2e92dd80a39276ccab5f59ec9c26e0f44`, tag `0.4.3` (2026-12-02) |

ECDC controls what the real file contains, so niess adopts their names rather than
mapping its own names onto theirs. Do not edit `bindings.yaml` here: a change belongs
upstream, and a local edit would be lost at the next refresh.

Where niess knows ECDC's file to be wrong, it corrects the loaded bindings instead, in
`niess.bifrost.ecdc.CORRECTED_SUFFIXES`: the chopper speeds are bound to `Spd_R`/`Spd_S`,
whose sign is the opposite of NeXus's, rather than `SpdNexus-R`/`SpdNexus-RB` (raised
on nexus-json-templates MR !314; ECDC-5388 tracks the IOCs serving them). Drop a correction once a refresh no longer needs it.

## Refreshing

```
cp <bifrost-nexus-config>/bindings.yaml src/niess/bifrost/ecdc/bindings.yaml
# update the commit above
python -m pytest tests/test_bifrost_ecdc_bindings.py
```

Each binding must either be used by niess or be listed, with a reason, in
`niess.bifrost.ecdc.NOT_SIMULATED`. The coverage test enforces this, so a binding that
ECDC adds or renames fails the test rather than going unnoticed.
