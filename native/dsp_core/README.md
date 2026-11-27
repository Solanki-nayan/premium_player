# dsp_core (shared C++17 DSP + analysis core)

Empty in Phase 1. Built from Phase 0 spikes / Phase 4:
`CMake` (Android NDK) and static lib / Swift package (iOS), Catch2 or GoogleTest
for offline tests. Rules from the architecture doc: no allocation, locks, I/O or
logging inside `process()`; SPSC parameter queue; true passthrough when bypassed.
