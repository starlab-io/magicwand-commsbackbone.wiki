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