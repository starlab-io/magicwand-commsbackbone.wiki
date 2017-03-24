Install Ubuntu 16.04 using default settings.

Install xen:

    $ sudo apt-get install xen-hypervisor-4.6-amd64

Restart

Setup networking:
    
    disable network manager:
        $ sudo service network-manager stop

    stop network manager from starting on boot:
        $ echo "manual" | tee /etc

    /etc/network/interfaces