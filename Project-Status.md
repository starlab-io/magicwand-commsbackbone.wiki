## Magicwand Project Plan

This page provides a three month, moving window project plan and is updated each week. It specifies which milestones are being worked on within the plan window and the current status. Milestones are listed in priority order (highest priority first).
* **Window:**  June/July/August 2018
* **Resources:** Alex Speasmaker (100%), Greg Pearson (100%)
* **End Date:** April 2019

***

### Milestone: Integration - Single INS
Single INS software stack running on DMZ system with TwoSixLabs software stack enabled.
* **State:** In Progress (waiting on TwoSixLabs verification)
* **Priority:** High
* **Completion:** StarLab test plan passes and TwoSixLab test plan passes
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/4)
* [Test Plan](https://github.com/twosixlabs/magicwand-commsbackbone/wiki/Test-Plan#base-integration---single-ins)

***
### Milestone: Instrumentation - basic monitoring, request and response
Provide an interface to the mwcomms driver that allows monitoring of network traffic to and from the protected application along with support for sending requests and receiving responses. This is the interface the analysis engine will use.
* **State:** In Progress
* **Priority:** High
* **Completion:** TBD
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/12)
* [Test Plan](https://github.com/twosixlabs/magicwand-commsbackbone/wiki/Test-Plan#TBD)

***


### Milestone: Integration - Multiple INS
Multiple INS instances running on DMZ system with TwoSixLabs software stack enabled.
* **State:** Not Started
* **Priority:** High
* **Completion:** StarLab test plan passes and TwoSixLab test plan passes
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/3)
* [Test Plan](https://github.com/twosixlabs/magicwand-commsbackbone/wiki/Test-Plan#base-integration---multiple-ins)

***

### Milestone: Instrumentation
Provide an interface to the mwcomms driver that allows monitoring of network traffic to and from the protected application. This should include the actual code, tests and a document describing the interface.
* **State:** In Progress
* **Priority:** High
* **Completion:** API document, StarLab test plan
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/12)
* [Test Plan](TBD)

***

### Milestone: Mitigation - basic interface
Provide an interface to the mwcomms / INS software stack that allows control over various mitigation techniques for LVDDOS attacks. This includes the interface, tests and documentation plus a simple mitigation action.
* **State:** Not Started
* **Priority:** High
* **Completion:** API document, StarLab test plan
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/5)
* [Test Plan](TBD)

***

### Milestone: Support for basic INS performance testing and reporting
Come up with a set of tools, scripts and documentation to allow basic Apache2 performance testing with and without INS stack.
* **State:** Not Started
* **Priority:** Low
* **Completion:** Tool/procedure to perform basic performance regression testing
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/10)
* [Test Plan](https://github.com/twosixlabs/magicwand-commsbackbone/wiki/Test-Plan#basic-performance-regression-testing)

***

### Milestone: Run Multiple Apps On The INS To Verify Robustness
Select several other applications to testing in the mwcomms/INS environment.
* **State:** In Progress (NGINIX working)
* **Priority:** Low
* **Completion:** Tool/procedure to perform basic performance regression testing
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/9)
* [Test Plan](https://github.com/twosixlabs/magicwand-commsbackbone/wiki/Test-Plan#basic-performance-regression-testing)

***

### Milestone: Bugs of the week
This milestone will be used to track non-blocking fixes and enhancements that don't fit into an existing milestone or are features found in completed milestones.
* **State:** In Progress
* **Priority:** Low
* **Completion:** Completion criteria and status tracked in individual issue
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/11)

***

**Legend**
* **State:** Not Started | In Progress | Blocked (reason) | Completed
* **Priority:** High | Low

**Process**
* Any milestone listed on this page must have the "Due Date" set to the target completion date.

***