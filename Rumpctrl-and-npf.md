I have added the rumpctrl project as a submodule in magicwand-commsbackbone/ins/rumpctrl

    - I'm wondering if this may require us to pull in updates from the rump source tree

Anyway, my goal is to get the npfctl binary running within a rumprun unikernel so that I can then incorporate it into the INS project and the INS will be able to handle messages with full fledged NPF commands from the mwcomms driver.
```
To run rumpctrl, update the submodules:

$ git submodule update --init

and run the command:
. rumpctrl.sh

```

So it seems the way rumpctrl works is by running the binaries and forwarding all syscalls to the the rump kernel instead of the host os.  Very interesting.

