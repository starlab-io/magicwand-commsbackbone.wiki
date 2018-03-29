### System setup
    - BIOS in Legacy mode
    - enable VT-d

### Install Ubuntu 16.04 desktop version
    - choose LVM disk layout
    - encrypt disk

### Install additional software
    $ sudo apt-get install openssh-server git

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

on pvm run: ??? where does this step go ???
    $ sudo apt-get install xen-utils make gcc zlib1g-dev libxen-dev

### Setup environment
    # create SSH key if needed (add to github)
    $ ssh-keygen

    # choose a directory for the project and clone the git repository
    $ mkdir -p /home/gregp/Projects/GIT
    $ cd /home/gregp/Projects/GIT
    $ git clone git@github.com:twosixlabs/magicwand-commsbackbone.git
    $ cd magicwand-commsbackbone
    $ pwd   # this directory is MWROOT
    $ whoami   # this is the PVM_USER

    # add the following environment variables to $HOME/.bashrc
    export MWROOT='/home/gregp/Projects/GIT/magicwand-commsbackbone'
    export PVM_USER='gregp'
    export PVM_USER_KEY='/home/gregp/.ssh/id_rsa'
    export INS_DIR=$MWROOT'/ins/ins-rump/apps/ins-app'
    export RUMP_IP='192.168.1.100'   # IP address of INS
    export PVM_IP='192.168.1.101'    # IP address of PVM
    export _GW='192.168.1.1'         # IP address of gateway

    # logout and log back in

### Setup Rump
    $ cd $MWROOT/ins/ins-rump
    $ source $MWROOT/ins/ins-rump/RUMP_ENV.sh

### Startup INS (Isolated Network Stack)
    $ $INS_DIR/run.sh

### Setup makesfiles and XenStore
    $ $MWROOT/util

Basic Setup

run mw_prep in util directory <-- copies contents of Makefile.template into Makefile for each project directory
) run mw_setkeys in util directory this sets up the /mw key root in the xenstore

) copy source code to PVM mw_copy_to_pvm You will need to have your public key shared with the PVM for this script to work correctly You will need to have PVM_USER set as well

) build rumprun source RUMP_ENV.sh RUMP_ENV.sh is located at $MWROOT/ins/ins-rump run dbgbuildrump or dbgrebuildrump

) build INS run make in $INS_DIR

) build mwcomms driver on PVM ~/protvm/kernel/mwcomms

) build shim ~/protvm/user/wrapper

)Add ld preload directive to /etc/apache2/envvars export LD_PRELOAD=/home/alex/protvm/user/wrapper/tcp_ip_wrapper.so

)Disable ipv6 in /etc/apache2/ports.conf Listen 0.0.0.0:80

Listen 0.0.0.0:443 Listen 0.0.0.0:443
)load driver insmod mwcomms.ko

) start the ins $INS_DIR/run.sh

)start apache sudo apache2ctl start

####For apache over wordpress##### DONT FORGET TO SET HOSTNAME USING WORDPRESS ADMIN UI

##Good wordpress install tutorials##### https://www.digitalocean.com/community/tutorials/how-to-install-wordpress-with-lamp-on-ubuntu-16-04 https://www.digitalocean.com/community/tutorials/how-to-install-linux-apache-mysql-php-lamp-stack-on-ubuntu-16-04
               