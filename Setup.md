Environment variables -> .bashrc

#******* MAGICWAND ENVIRONMENT VARIABLES *********

export RUMP_IP='10.30.30.138'
export PVM_IP='10.30.30.34'
export _GW='10.30.30.254'

#set project root
export MWROOT='/home/alex/magicwand-commsbackbone'
export INS_DIR=$MWROOT'/ins/ins-rump/apps/ins-app'
export PVM_USER='alex'
export PVM_USER_KEY='/home/alex/.ssh/id_rsa'
export XD3_INS_RUN_FILE=$INS_DIR'/ins-rump.run'

cd $MWROOT/ins/ins-rump/
source $MWROOT/ins/ins-rump/RUMP_ENV.sh 2>&1 > /dev/null
cd - 2>&1 > /dev/null
