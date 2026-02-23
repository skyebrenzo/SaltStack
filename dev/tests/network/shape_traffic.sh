#!/bin/bash

########################################################
#
#  This is a traffic shaping script, which allows us
#  cause acrtificial disruptions in the networking layer
#  at the Kernel level.
#
#  More info here:
#  https://wiki.linuxfoundation.org/networking/netem
#  http://www.cs.unm.edu/~crandall/netsfall13/TCtutorial.pdf
#
########################################################

#  Network interface, the script will impact.
#  To get a list of all available interfaces, run
#  ifconfig -a
#  or
#  ip link show
export NI=eth0

#  Traffic shaping device name
export TC_DEV=dev

# latency
export LATENCY=9000ms

# packet loss
export LOSS=5%

# packet corruption
export CORRUPTION=5%

# packet re-ordering
export GAP=5
export DELAY=10ms
export REORDER=25%

########################################################

echo ""
echo "Traffic Shaping Util"
echo `date` `hostname`

if [[ $1 == "-start" ]]; then
  # latency
  sudo tc qdisc add $TC_DEV $NI root netem delay $LATENCY

  # packet loss
  sudo tc qdisc change $TC_DEV $NI root netem loss $LOSS

  # packet corruption
  sudo tc qdisc change $TC_DEV $NI root netem corrupt $CORRUPTION

  # packet re-ordering
  sudo tc qdisc change $TC_DEV $NI root netem gap $GAP delay $DELAY reorder $REORDER

elif [[ $1 == "-stop" ]]; then
  sudo tc qdisc del $TC_DEV $NI root
else
  echo "Use either -start to shape the traffic or -stop to reset changes."
fi
