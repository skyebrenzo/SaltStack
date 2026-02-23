
##Telegraf State

Telegraf is entirely plugin driven. All metrics are gathered from the
 declared inputs, and sent to the declared outputs.

 Plugins must be declared in here to be active.
 To deactivate a plugin, comment out the name and any variables.

 Use 'telegraf -config telegraf.conf -test' to see what metrics a config
 file would generate.

 Use config.md file to review what configurations can be added to the agent settings
https://github.com/SymphonyOSF/telegraf/blob/master/docs/CONFIGURATION.md

 Environment variables can be used anywhere in this config file, simply prepend
 them with $. For strings the variable must be within quotes (ie, "$STR_VAR"),
 for numbers and booleans they should be plain (ie, $INT_VAR, $BOOL_VAR)

###Adding additional tags
If adding additional tags, ensure they have a default value stored in the INC file

###Adding your input template file
Use import INC.sls for any global variables needed in your jinja template
Any unique variables can be set within your jinja file
See nginx.jinja for an example



###Adding your input plugins files
--You can add your component manually in a separate state as telegraf is a highstate but if you are utilizing STYPE/SROLES on your host, the correct files will be deployed as expected.

If it doesn't get deployed, that is a YOU problem
Solution:
```
  Bash# fix your stypes/roles
```
*This state was built to be dynamically usable not cluttered with your junk*
