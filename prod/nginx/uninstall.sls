nginx_uninstall:
  pkg.removed:
    - name: nginx

nginx_fs_uninstall:
  pkg.removed:
    - name: nginx-filesystem

nginx_httpd_tools_uninstall:
  pkg.removed:
    - name: httpd-tools

