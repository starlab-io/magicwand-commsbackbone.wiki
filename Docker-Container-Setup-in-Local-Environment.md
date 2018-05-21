### In Home Directory:
```
mkdir ins-production

cd ins-production

git clone git@github.com:twosixlabs/magicwand.git
git clone git@github.com:twosixlabs/magicwand-appinstrumentation.git
git clone git@github.com:twosixlabs/magicwand-commsbackbone.git
```
***
# Installing Docker on the PVM

See [Installing Docker from the Repository](https://docs.docker.com/engine/installation/linux/docker-ce/ubuntu/#install-using-the-repository)

# WARNING:
you will need at LEAST 50GB of space on the PVM to install the containers, if you need to resize your disk image, instructions can be found here: 
https://superuser.com/questions/693158/can-i-expand-the-size-of-a-file-based-disk-image

```
$ dd if=/dev/zero bs=512 number=100 >> disk.img  for growing the partition by 50GB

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