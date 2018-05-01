Test Plan - Core XD3 framework

## Phase 1 - Continuous Integration
Use Jenkins to automate basic testing ? 

## Phase 2 - Integration
Basic configuration working allowing for integration into larger TwoSixLabs environment.

### Configuration
    - Single INS
    - Single PVM
    - Apache2 + WordPress
    - TCP wrapper library
    - default Apache2 configuration (including mpm_prefork)

### Testing
    - Launch Firefox load apache2 web page multiple times (firefox disk/memory caching disabled)
    - Run apache benchmark in a loop for one hour (ab -n 500 -c 10 http://xd3-pvm:80/ ; sleep 300)
    - Run apache benchmark in a loop for 25 iterations (ab -n 500 -c 10 http://xd3-pvm:80/ ; stop apache2 ; start apach2)
    - Start/stop full stack several times (load mwcomms, start INS, start apache2, run ab, stop apache2, unload mwcomms, destroy INS)

### Monitoring
    - Firefox web browser display
    - Apache Benchmark output
    - mwcomms driver messages in /var/log/kern.log
    - INS logging
    - TCP wrapper logging (/var/log/output/ins_*.log)
    - Monitor Apache2 related processes with "htop"

### Verification
    - Firefox displays WordPress home page correctly, no hangs, no long pauses while loading
    - ApacheBench runs to completion and has zero Failed requests, no hangs or long pauses
    - Apache2 shutdowns properly with no long pauses, warnings or errors
    - TCP wrapper unloads properly with no hangs, warnings or errors
    - mwcomms driver unloads properly with no hangs, long pauses, warnings or errors
    - INS is destroyed with no hangs, long pauses, warnings or errors
    - No zombie Apache2 related process after shutdown

### Enhancements
    - Add testing of multiple INS instances using "frontend" utility (maximum INS instances = ?)
    - Add additional stress when multiple INS instances are running ?
    - Add auto

## Phase 3 - Diversification
Ability to gather information from web traffic for examination and ?
What is this piece composed of and how do we test ?

## Phase 4 - ?