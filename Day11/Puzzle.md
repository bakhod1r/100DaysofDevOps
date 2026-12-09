# Day 11: Install and configure Tomcat server

The Nautilus application development team recently finished the beta version of one of their Java-based applications, which they are planning to deploy on one of the app servers in Stratos DC. After an internal team meeting, they have decided to use the tomcat application server. Based on the requirements mentioned below complete the task:

a. Install tomcat server on App Server 3 (hostname stapp03).

b. Configure it to run on port 3000.

c. There is a ROOT.war file on Jump host at location /tmp.

Deploy it on this tomcat server and make sure the webpage works directly on base URL i.e curl http://stapp03:3000

**Note:** You can find the infrastructure details by clicking on the Details of all Users and Servers button on the top-right section of the page. Connect to the app server from the jump host with SSH using its short hostname and the app server user listed there; that user can use sudo. Any Tomcat installation (the package or the Apache Tomcat binary) is fine.
