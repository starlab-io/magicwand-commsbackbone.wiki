Since this is the second pass on performance I want to document how I am gathering performance metrics, and try to learn the trace-cmd frontend for the ftrace utility in Linux.

Our module is named mwcomms so a 
```
$ sudo trace-cmd record -p function_graph -l :mod:mwcomms
```
To view the trace buffer:
```
$ sudo trace-cmd show
```

sudo trace-cmd profile -l :mod:mwcomms

Time measurements include these symbols for easy reference:  Taken from:
https://raw.githubusercontent.com/torvalds/linux/v4.4/Documentation/trace/ftrace.txt
	  '$' - greater than 1 second
	  '@' - greater than 100 milisecond
	  '*' - greater than 10 milisecond
	  '#' - greater than 1000 microsecond
	  '!' - greater than 100 microsecond
	  '+' - greater than 10 microsecond
	  ' ' - less than or equal to 10 microsecond.
