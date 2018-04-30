Output for the following scenario:

Original Apache Process: 12710
Root process: 12711 </br>
First Apache server: 12712 </br>
Apache Servers: 12713, 12714, 12715, 12716 </br>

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

[[docs/apache2.trace]]
