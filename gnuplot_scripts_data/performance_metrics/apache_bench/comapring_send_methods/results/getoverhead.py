
insfile = open( "./no_sync.dat", "r" )
rawfile = open( "./raw.dat", "r" )

outfile = open("./no_sync_overhead.dat", "w")

#Discard first lines
insfile.readline()
rawfile.readline()

i = 0
total = 0

for line in insfile.readlines():

    i += 1

    insval = float( line.split()[1] )
    rawval = float( rawfile.readline().split()[1] )

    print insval, " - ", rawval, " = ", insval - rawval

    total += insval - rawval

print "Average: ", total, "/", i, " = ", total/i
    
#line = insfile.readline()
#print line.split()
#split = line.split()
#print split[0]

insfile.close()
rawfile.close()
outfile.close()
