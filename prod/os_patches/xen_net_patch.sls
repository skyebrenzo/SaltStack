{# dropped packets patch #}
{# xen_netfront: xennet: skb rides the rocket: 19 slots #}

{% from 'common/env_vars.sls' import cloud_provider -%}

{% if cloud_provider in ['aws','docker'] -%}
xen_net_test1:
  cmd.run:
    - name: echo "interface:"" $(route |grep default |awk '{print $8}')"

xen_net_patch1_echo:
  cmd.run:
    - name: echo "disabling TCP segmentation offload (TSO)..."

xen_net_patch1:
  cmd.run:
    - name: ethtool -K $(route |grep default |awk '{print $8}') tso off

xen_net_patch2_echo:
  cmd.run:
    - name: echo "disabling scatter gather (SG)..."

xen_net_patch2:
  cmd.run:
    - name: ethtool -K $(route |grep default |awk '{print $8}') sg off

xen_net_patch3_echo:
  cmd.run:
    - name: echo "setting MTU to 1500..."

xen_net_patch3:
  cmd.run:
    - name: ifconfig $(route |grep default |awk '{print $8}') mtu 1500

{% endif %}
