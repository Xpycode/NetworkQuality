# Network Tools

## Diagnostics

Choose Ping, Traceroute, or DNS and enter the host to investigate. Ping measures response times and packet loss. Traceroute lists responding hops along the route. DNS looks up records for a domain. A host or router may block diagnostic probes; a missing response does not by itself prove a connection fault.

## Multi-Server

Compare Apple, Cloudflare, and M-Lab measurements. Providers use different servers and methods, so results need not match. Repeat under similar conditions before drawing conclusions.

## Route Map

Trace a destination and show geographic information for responding hops. Locations are estimates from IP lookup data and may not represent the router's physical position.

## LAN Speed

Open NetworkQuality on two Macs on the same local network. Enable **Server Mode** on the receiving Mac. On the other Mac, select it from **Available Devices**, then choose **Run Test**. If discovery fails, check that both devices are on the same network and that local networking is allowed. Turn Server Mode off when finished.

## VPN Compare

Choose **Run VPN Comparison**. The app runs two tests and prompts you to toggle your VPN between them; change the connection in your VPN app and wait for testing to continue. NetworkQuality does not configure your VPN. A difference may reflect the VPN server, route, or changing conditions; it is not proof of ISP throttling.
