### In Home Directory:
```
mkdir ins-production

cd ins-production

$ git clone git@github.com:twosixlabs/magicwand.git
$ git clone git@github.com:twosixlabs/magicwand-appinstrumentation.git
$ git clone git@github.com:twosixlabs/magicwand-commsbackbone.git

Run the following commands to prepare the repository
$ git checkout develop

$ cd magicwand-commsbackbone/util

$ ./mw_prep
```
***
# Installing Docker on the PVM

See [Installing Docker from the Repository](https://docs.docker.com/engine/installation/linux/docker-ce/ubuntu/#install-using-the-repository)

# WARNING:
you will need at LEAST 50GB of space on the PVM to install the containers

```
To grow the partition by 50GB
$ dd if=/dev/zero bs=512 number=100 >> disk.img  

Then from within the pvm:
$ resize2fs /dev/xvda2
```

***

## The Docker Images
The Dockerfiles that build the base images stopped working due to an upstream change in the llvm code that as far as I know has not been fixed yet, so we have to manually copy prebuilt images into our server.

The docker image files are:
```
llvm-xray-apache-wp.tar  
llvm-xray-base-clean.tar  
llvm-xray-httpd.tar
```

These files are located on the DMZ server in the directory:
```
/usr/local/share/docker-images
```
These files will need to be copied to your local environment over the vpn which can take several hours.

To install these images, run the following commands:
```
docker load -i llvm-xray-httpd.tar
docker load -i llvm-xray-base-clean.tar
docker load -i llvm-xray-apache-wp.tar
```

```
cd ~/ins-production/magicwand-appinstrumentation/suts/xray-apache-wp
sudo ./build.sh
````
### tip
If when trying to connect to the wordpress page you get the error "Error establishing a database connection" it might be because you need to change the "DB_HOST" value in config/wp-config.php from 'localhost' to '127.0.0.1:3306'

also add config.json { "hostname":"wordpress_hostname" } file tingy

If you get the error "Fatal error: Can't open and lock privilege tables: Got error 140 from storage engine"
you need the aufs filesystem, working on figureing out how to enable that now
$ sudo apt-get install \
    linux-image-extra-$(uname -r) \
    linux-image-extra-virtual
