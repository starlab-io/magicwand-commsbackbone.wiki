Output for the following scenario:

Original Apache Process: 12710 <br/>
Root process: 12711 <br/>
First Apache server: 12712 <br/>
Apache Servers: 12713, 12714, 12715, 12716 <br/>

```
<IfModule mpm_prefork_module>
        StartServers              1
        MinSpareServers           0
        MaxSpareServers           3
        MaxRequestWorkers         4
        MaxConnectionsPerChild    0
</IfModule>
```
Loading the Wordpress Start Page Once:

[apache2.trace](https://raw.githubusercontent.com/twosixlabs/magicwand-commsbackbone/reap_sockets/docs/apache2.trace?token=ADQu11pIkGmtyi24873LsS96XTY-cmcUks5a8IqcwA%3D%3D)



```
624   20:20:47 <... accept resumed> {sa_family=AF_INET, sin_port=htons(42644), sin_addr=inet_addr("10.30.30.107")}, [16]) = 8
624   20:20:47 semop(491520, [{0, 1, SEM_UNDO}], 1) = 0
607   20:20:47 <... semop resumed> )    = 0
624   20:20:47 getsockname(8,  <unfinished ...>
607   20:20:47 accept(3,  <unfinished ...>
624   20:20:47 <... getsockname resumed> {sa_family=AF_INET, sin_port=htons(80), sin_addr=inet_addr("10.30.30.103")}, [16]) = 0
624   20:20:47 fcntl(8, F_GETFL)        = 0x2 (flags O_RDWR)
624   20:20:47 fcntl(8, F_SETFL, O_RDWR|O_NONBLOCK) = 0
624   20:20:47 read(8, "GET /wp-content/themes/twentyseventeen/assets/images/header.jpg HTTP/1.1\r\nHost: wordpress_hostname\r\nConnection: keep-alive\r\nPragma: no-cache\r\nCache-Control: no-cache\r\nUpgrade-Insecure-Requests: 1\
r\nUser-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/66.0.3359.139 Safari/537.36\r\nAccept: text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8\r\nAccept-En
coding: gzip, deflate\r\nAccept-Language: en-US,en;q=0.9\r\n\r\n", 8000) = 478
624   20:20:47 gettimeofday({1526329247, 817939}, NULL) = 0
624   20:20:47 stat("/opt/httpd/htdocs/wp-content/themes/twentyseventeen/assets/images/header.jpg", {st_mode=S_IFREG|0644, st_size=114854, ...}) = 0
624   20:20:47 open("/opt/httpd/htdocs/wp-content/themes/twentyseventeen/assets/images/header.jpg", O_RDONLY) = 9
624   20:20:47 setsockopt(8, SOL_TCP, TCP_CORK, [1], 4) = 0
624   20:20:47 writev(8, [{"HTTP/1.1 200 OK\r\nDate: Mon, 14 May 2018 20:20:47 GMT\r\nServer: Apache/2.2.11 (Unix) PHP/5.5.38\r\nLast-Modified: Sat, 12 May 2018 23:46:32 GMT\r\nETag: \"3e476-1c0a6-56c0adcc4e577\"\r\nAccept-Ranges:
 bytes\r\nContent-Length: 114854\r\nKeep-Alive: timeout=5, max=100\r\nConnection: Keep-Alive\r\nContent-Type: image/jpeg\r\n\r\n", 306}], 1) = 306
624   20:20:47 sendfile(8, 9, [0] => [86574], 114854) = 86574
624   20:20:47 setsockopt(8, SOL_TCP, TCP_CORK, [0], 4) = 0
624   20:20:47 poll([{fd=8, events=POLLOUT}], 1, 300000) = 1 ([{fd=8, revents=POLLOUT}])
624   20:20:47 sendfile(8, 9, [86574] => [114854], 28280) = 28280
624   20:20:47 read(8, 0x1a37378, 8000) = -1 EAGAIN (Resource temporarily unavailable)
624   20:20:47 write(6, "10.30.30.107 - - [14/May/2018:20:20:47 +0000] \"GET /wp-content/themes/twentyseventeen/assets/images/header.jpg HTTP/1.1\" 200 114854\n", 132) = 132
624   20:20:47 close(9)  
```

This is the vanilla output of one resource, 
```
wget http://wordpress_hostname/wp-content/themes/twentyseventeen/assets/images/header.jpg
```

Differences between this output and the newer apache we've been testing against
1) accept instead of accept4 - instead of accept4 with the socket options, accept is called, and fcntl is called immediately after to set the SOCK_NONBLOCK option.

2) TCP_CORK is an option that is being set that I don't fully understand.
