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

***

## The Docker Images
The Dockerfiles that build the base images stopped working due to an upstream change in the llvm code that as far as I know has not been fixed yet, so we have to manually copy prebuilt images into our server.
# These files are:
llvm-xray-apache-wp.tar  
llvm-xray-base-clean.tar  
llvm-xray-httpd.tar

And I have copied them into the /usr/local/shared directory of the twosix server on the DMZ.
These are large files and will take a long time to copy locally.

run the images-to-tar.sh script which should install all the base docker images

```
docker load -i llvm-xray-httpd.tar
```