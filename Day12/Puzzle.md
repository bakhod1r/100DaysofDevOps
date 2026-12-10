# Day 12: Linux network services

Our monitoring tool has reported an issue in Stratos Datacenter. One of our app servers has an issue, as its Apache service is not reachable on port 3003 (which is the Apache port). The service itself could be down, the firewall could be at fault, or something else could be causing the issue.

Find the faulty app server and use tools like telnet, ss, curl, etc. to find and fix the issue. Also make sure Apache is reachable from the jump host without compromising any security settings (do not stop or disable the firewall, and do not flush its rules: allow only the Apache port).

Once fixed, Apache must answer on port 3003 on every app server. Test from the jump host with curl http://stapp01:3003, curl http://stapp02:3003 and curl http://stapp03:3003.

**Note:** Do not change the website content in /var/www/html; fix the cause of the issue instead.
