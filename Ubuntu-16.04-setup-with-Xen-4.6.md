Install Ubuntu 16.04 using default settings.

Install xen:

    $ sudo apt-get install xen-hypervisor-4.6-amd64

Restart

Setup networking:
    
    disable network manager:
        $ sudo service network-manager stop

    stop network manager from starting on boot:
        $ echo "manual" | sudo tee /etc/init/network-manager.override

    make sure bridge utils is installed
        $sudo apt-get install bridge-utils

/etc/network/interfaces:

    auto lo <interface> xenbr0
    iface lo inet loopback
    
    iface <interface> inet manual
    
    iface xenbr0 inet dhcp
        bridge_ports <interface>

run script <insert script>


on pvm run:
    $ sudo apt-get install xen-utils make gcc zlib1g-dev libxen-dev
               