## Complete setup from scratch

### System configuration
    - BIOS in Legacy mode
    - enable VT-d

### Install Ubuntu 16.04 desktop version
    - choose LVM disk layout
    - encrypt disk

### Install latest Linux 4.4.0 kernel

    $ sudo apt-cache search 'linux-image-4.4.0-([1-9]*)-generic'
    $ sudo apt-get install <latest_kernel>
    $ sudo shutdown -r now

    # May have to hit "Esc" during boot to manually select Linux 4.4.0 kernel

### Install additional software on Dom0
    $ sudo apt-get install openssh-server gcc git zlib1g-dev

### Install Xen
    $ sudo apt-get install xen-hypervisor-4.6-amd64 xen-tools libxen-dev

    # reboot system off Xen kernel (this kernel will be the default in grub)
    $ sudo shutdown -r now

    # verify the installation suceeded
    $ sudo xl list

### Setup bridged networking on Dom0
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

### Setup XD3 software on Dom0
    # create SSH key if needed (add to github)
    $ ssh-keygen

    # choose a directory for the project and clone the git repository
    $ mkdir -p /home/gregp/Projects/GIT
    $ cd /home/gregp/Projects/GIT
    $ git clone git@github.com:twosixlabs/magicwand-commsbackbone.git
    $ cd magicwand-commsbackbone
    $ pwd   # this directory is MWROOT

### Create and boot protected VM (PVM)
    # create new Xen instance for PVM
    $ sudo xen-create-image \
          --genpass=0 \
          --password=root \
          --hostname=xd3-pvm \
          --dhcp \
          --dir=$HOME \
          --dist=xenial \
          --vcpus=1 \
          --memory=2048MB \
          --size=20G \
          | tee create-guest.log

    # load the loopback driver (if using --dir option above)
    $ sudo modprobe loop max_loop=255

    # boot the PVM guest
    $ sudo xl create /etc/xen/xd3-pvm.cfg

    # obtain the PVM guest console (login as user "root" with password "root")
    $ sudo xl console xd3-pvm

        # check kernel version (mwcomms driver requires version 4.4.x)
        $ uname -r

        # create non-root user
        $ adduser pvm
        $ usermod -aG sudo pvm

        # install additional software
        $ apt-get install make gcc  apache2 w3m
        $ apt-get install linux-headers-$(uname -r)

        # obtain the PVM guest IP address and gateway
        $ ip addr show eth0 | grep 'inet '   # this is the PVM_IP

        # drop the PVM guest console
        $ Ctrl-]

### Setup environment on Dom0
    $ ip route | grep default   # this is the _GW
    # add the following environment variables to $HOME/.bashrc
    export MWROOT='/home/gregp/Projects/GIT/magicwand-commsbackbone'
    export PVM_USER='pvm'
    export INS_DIR=$MWROOT'/ins/ins-rump/apps/ins-app'
    export RUMP_IP='192.168.1.100'   # Free IP address for Rump/INS
    export _GW='192.168.1.1'         # IP address of Rump/INS gateway
    export PVM_IP='192.168.1.101'    # IP address of PVM

    # logout and log back in

### Setup software build environment on Dom0
    $ cd $MWROOT/util

    # copy contents of Makefile.template into Makefile for each project directory
    $ ./mw_prep

    # destroy current INS
    $ sudo xl destroy mw-ins-rump

    # set up the /mw key root in the XenStore
    $ ./mw_setkeys

    # copy mwcomms source code to PVM
    $ ssh-copy-id $PVM_USER@$PVM_IP
    $ ./mw_copy_to_pvm

    # build rumprun (using shell defined function)
    $ cd $MWROOT/ins/ins-rump
    $ source RUMP_ENV.sh
    # both 'dbgbuildrump' and 'dbgrebuildrump' are available
    # 'dbgrebuildrump' attempts to cleanup previous builds
    $ dbgrebuildrump

### Setup PVM
    $ ssh $PVM_USER@$PVM_IP

    # build shim
    $ cd ~/protvm/user/wrapper
    $ make

    # add ld preload directive to apache2
    $ sudo vi /etc/apache2/envvars
    export LD_PRELOAD=/home/pvm/protvm/user/wrapper/tcp_ip_wrapper.so

    # disable ipv6 in apache2(add '0.0.0.0:' to each port listed)
    $ sudo vi /etc/apache2/ports.conf
    Listen 0.0.0.0:80
    Listen 0.0.0.0:443
    Listen 0.0.0.0:443

    # build and load mwcomms driver on PVM
    $ cd ~/protvm/kernel/mwcomms
    $ make

    # load driver
    $ sudo insmod mwcomms.ko

    # setup Apache2 modules
    $ sudo a2dismod mpm_event
    $ sudo a2enmod mpm_prefork

### Build and start INS on Dom0
    # ensure any previous INS instance has been destroyed
    # and XenStore is initialized and old keys are cleared
    $ cd $INS_DIR
    $ make
    $ ./run.sh

### Start Apache2 on PVM
    $ sudo mkdir -p /var/log/output
    $ sudo apache2ctl start

### Test setup is working on Dom0
    # navigate to INS IP, should see default Apache2 webpage
    $ firefox --new-tab $RUMP_IP

## Re-setup after a Dom0 reboot

### Dom0
    $ sudo modprobe loop max_loop=255
    $ sudo xl create /etc/xen/xd3-pvm.cfg
    $ cd $MWROOT/util
    $ ./mw_prep
    $ ./mw_setkeys
    $ cd $MWROOT/ins/ins-rump
    $ source RUMP_ENV.sh
    $ dbgrebuildrump

### PVM
    $ ssh $PVM_USER@$PVM_IP
    $ cd ~/protvm/kernel/mwcomms
    $ sudo insmod mwcomms.ko

### Dom0
    $ cd $INS_DIR
    $ make
    $ ./run.sh

### PVM
    $ sudo mkdir -p /var/log/output
    $ sudo apache2ctl start

### Dom0
    $ firefox --new-tab $RUMP_IP





    # NOTE: for Apache over Wordpress set HOSTNAME using Wordpress admin UI

    # good wordpress install tutorials at:
    # https://www.digitalocean.com/community/tutorials/how-to-install-wordpress-with-lamp-on-ubuntu-16-04 
    # https://www.digitalocean.com/community/tutorials/how-to-install-linux-apache-mysql-php-lamp-stack-on-ubuntu-16-04