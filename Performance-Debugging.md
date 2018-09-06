Since this is the second pass on performance I want to document how I am gathering performance metrics, and try to learn the trace-cmd frontend for the ftrace utility in Linux.

Our module is named mwcomms so a 
```
$ sudo trace-cmd record -p function_graph -l :mod:mwcomms
```
To view the trace buffer:
```
$ sudo trace-cmd show
```