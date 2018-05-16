## PVM Setup with Apache v2.2.11
This assumes the bare metal Ubuntu 16.04 Xen environment is already setup.

### Create and boot protected VM (PVM) on Dom0
    # create new Xen instance for PVM
    $ sudo xen-create-image \
          --genpass=0 \
          --password=root \
          --hostname=xd3-pvm2 \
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
    $ sudo xl create /etc/xen/xd3-pvm2.cfg

    # obtain the PVM guest console (login as user "root" with password "root")
    $ sudo xl console xd3-pvm2

        # check kernel version (mwcomms driver requires version 4.4.x)
        $ uname -r

        # create non-root user
        $ adduser pvm
        $ usermod -aG sudo pvm

        # install additional software
        $ apt-get update ; apt-get dist-upgrade
        $ apt-get install make gcc wget linux-headers-$(uname -r)

        # obtain the PVM guest IP address and gateway
        $ ip addr show eth0 | grep 'inet '   # this is the PVM_IP

        # change hostname in /etc/hostname and /etc/hosts to "xd3-pvm"
        $ sudo shutdown -r now

        # install and configure apache v2.2.11
        $ mkdir -p /opt/httpd/src ; cd /opt/httpd
        $ wget http://archive.apache.org/dist/httpd/httpd-2.2.11.tar.gz
        $ tar -zxvf httpd-2.2.11.tar.gz -C src
        $ cd src/httpd-2.2.11
        $ ./configure --prefix=/opt/httpd/ --with-included-apr
        $ make
        $ make install

        # add ld preload directive to apache
        $ vi /opt/httpd/bin/envvars
        export LD_PRELOAD=/home/pvm/protvm/user/wrapper/tcp_ip_wrapper.so

        # disable ipv6
        $ sudo vi /opt/httpd/conf/httpd.conf
        Listen 0.0.0.0:80
        Listen 0.0.0.0:443

        # set apache server hostname
        $ sudo vi /opt/httpd/conf/httpd.conf
        ServerName xd3-pvm

        # disable sendfile
        $ sudo vi /opt/httpd/conf/httpd.conf
        EnableSendfile off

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
    $ make clean ; make

    # add ld preload directive to apache2
    $ sudo vi /etc/apache2/envvars
    export LD_PRELOAD=/home/pvm/protvm/user/wrapper/tcp_ip_wrapper.so

    # disable ipv6 in apache2(add '0.0.0.0:' to each port listed)
    $ sudo vi /etc/apache2/ports.conf
    Listen 0.0.0.0:80
    Listen 0.0.0.0:443

    # build and load mwcomms driver on PVM
    $ cd ~/protvm/kernel/mwcomms
    $ make clean ; make

    # load driver
    $ sudo ./load.sh

    # setup Apache2 modules
    $ sudo a2dismod mpm_event
    $ sudo a2enmod mpm_prefork

### Build and start INS on Dom0
    # ensure any previous INS instance has been destroyed
    # and XenStore is initialized and old keys are cleared
    $ cd $INS_DIR
    $ make clean ; make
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
    $ sudo ./load.sh

### Dom0
    $ cd $INS_DIR
    $ ./run.sh

### PVM
    $ sudo apache2ctl start

### Dom0
    $ firefox --new-tab $RUMP_IP
    # NOTE: To generate more Apache2 load, set the following parameters in Firefox "about:config"
    # browser.cache.memory.enable "false"
    # browser.cache.disk.enable "false"

## Setup if switching magicwand-commsbackbone branches

### Dom0
    # cleanup existing git branch
    $ cd $MWROOT
    $ git checkout -- .
    $ git clean -d -f
    $ git checkout <branch>

### PVM
    # cleanup existing source code
    $ cd ; rm -rf common exports protvm util

### continue with full setup