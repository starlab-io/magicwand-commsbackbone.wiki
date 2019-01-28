first text

Very Important to have PVM set to ONE cpu in the xen config file or else GDB will not work properly.


/home/alex/ins-production/magicwand-commsbackbone/test/test_artifacts/start_vm
* destroys pvm
* recreates it
* kills gdb and ssh sessions
* starts pvm 

the load.sh script prints out the .bss and .text sections of 
load driver and run gdb macro in test_artifacts > addsym <