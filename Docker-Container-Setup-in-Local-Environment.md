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


copy the images llvm-xray-apache-wp.tar  llvm-xray-base-clean.tar  llvm-xray-httpd.tar into the ins-production/magicwand-appinstrumenation/

run the images-to-tar.sh script which should install all the base docker images

```
docker load -i llvm-xray-httpd.tar
```