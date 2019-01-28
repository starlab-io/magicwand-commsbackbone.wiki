### Debugging mwcomms driver from pvm

***Very Important to have PVM set to ONE cpu in the xen config file or else GDB will not work properly.***

```
Create pvm and copy relevant source files using the mw_copy_to_pvm script
$ $MWROOT/util/mw_copy_to_pvm

On the PVM side in the mwcomms directory, make sure the following lines are not commented out
ccflags-y += -DMYTRAP
ccflags-y += -DMYDEBUG

MYTRAP enables the DEBUG_EMIT_BREAKPOINT() macro
MYDEBUG enables the MWSOCKET_DEBUG_OPTIMIZE_OFF directive that turns off compiler optimizations on a per function basis, which is needed to step through your code.  This macro will need to be defined for any new functions that you may have added that you would like to step through using gdb

Build the mwcomms driver on the PVM side:
$ cd $MWROOT/protvm/kernel/mwcomms
$ make clean all

On Dom0 copy the gdbinit file into the mwcomms directory in the tmp folder.

On Dom0 run start script as sudo
$ $MWROOT/test/test_artifacts/start_vm

Add gdbinit file to newly created directory
$ cp $MWROOT/test/test_artifacts/gdbinit_mwcomms /tmp/mwpvm/protvm/kernel/mwcomms
```
