the tomcat state should only contain tomcat related settings.

Rule 1 - Minimum Viable

The tomcat state must define all values necessary for tomcat to start up properly.  All necessary values must have default values.  Some optional
values can also be set.

Example -
- Required: catalina.properties file; server.xml
- Optional: heap settings


Rule 2 - App States

any application specific settings should not be in the tomcat state but should be in a higher level, application specific state.
the higher level application specific state will first 'install tomcat'.
the higher level application specific state will then  override the default tomcat settings.

Example -
- App Setting - server.xml values may change
- App Setting - "-D" arguments - these are mostly app specific (e.g. hazelcast)
- App Setting - specific heap levels that make more sense for given apps...(e.g. hazelcast)


