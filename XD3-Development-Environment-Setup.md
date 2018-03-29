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

### Basic Setup
    $ cd $MWROOT/util

    # copy contents of Makefile.template into Makefile for each project directory
    $ ./mw_prep

    # set up the /mw key root in the XenStore
    $ ./mw_setkeys

    # copy source code to PVM (need to have PVM_USER public key share with PVM ???)
    $ ./mw_copy_to_pvm

    # build rumprun
    $ cd $MWROOT/ins/ins-rump
    $ source RUMP_ENV.sh
    $ ./dbgbuildrump   # build from scratch ???
    or
    $ ./dbgrebuildrump   # re-build ???

    # build INS
    $ cd $INS_DIR
    $ make

    # build mwcomms driver on PVM
    $ ~/protvm/kernel/mwcomms

    # build shim
    $ ~/protvm/user/wrapper

    # add ld preload directive to /etc/apache2/envvars
    export LD_PRELOAD=/home/gregp/protvm/user/wrapper/tcp_ip_wrapper.so   # where does this come from ???

    # disable ipv6 in /etc/apache2/ports.conf
    Listen 0.0.0.0:80
    Listen 0.0.0.0:443
    Listen 0.0.0.0:443

    # load driver
    $ insmod mwcomms.ko

    # start the INS
    $ $INS_DIR/run.sh

    # start apache
    $ sudo apache2ctl start

    # NOTE: for Apache over Wordpress set HOSTNAME using Wordpress admin UI

    # good wordpress install tutorials at:
    # https://www.digitalocean.com/community/tutorials/how-to-install-wordpress-with-lamp-on-ubuntu-16-04 
    # https://www.digitalocean.com/community/tutorials/how-to-install-linux-apache-mysql-php-lamp-stack-on-ubuntu-16-04