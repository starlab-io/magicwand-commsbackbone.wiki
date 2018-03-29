### System setup
    - BIOS in Legacy mode

### Install Ubuntu 16.04 desktop version
    - choose LVM disk layout
    - encrypt disk ? 

### Install Xen
    $ sudo apt-get install xen-hypervisor-4.6-amd64

    # reboot system off Xen kernel (this kernel will be the default in grub)
    $ sudo shutdown -r now

    # verify the installation suceeded
    $ sudo xl list

### Setup bridged networking
    # stop and disable Network Manager (systemd method)
    $ sudo systemctl stop network-manager
    $ sudo systemctl disable network-manager

    # install bridge-utils software
    $ sudo apt-get install bridge-utils

    # setup /etc/network/interfaces file,
    # where <interface> is your wired network interface

    auto lo <interface> xenbr0
    iface lo inet loopback
    
    iface <interface> inet manual
    
    iface xenbr0 inet dhcp
        bridge_ports <interface>

    # reboot system so new network settings take effect
    $ sudo shutdown -r now

    # verify network
    $ brctl show

### continue setup ???

run script <insert script>


on pvm run:
    $ sudo apt-get install xen-utils make gcc zlib1g-dev libxen-dev
               