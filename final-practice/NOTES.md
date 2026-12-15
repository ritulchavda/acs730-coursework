# Application Monitoring

The ApplicationHealthy metric would have dropped to zero if the incorrect container port left the deployment without ready pods to serve requests at /healthz.
I chose a threshold below 1 for two consecutive one-minute periods so that a brief startup delay would not trigger an unnecessary alert while a sustained outage would.
