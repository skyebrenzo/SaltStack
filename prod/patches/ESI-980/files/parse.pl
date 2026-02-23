use strict;

my $ids = {};

my $msgId = undef;
my $type = undef;

# ../symphony.log.2017-12-01.1.gz:2017-12-01 00:00:06,839 INFO  [com.symphony.xpod.comm.shared.handlers.ToKafkaHandler] (nioEventLoopGroup-3-10) adORwR:GQO2Uw   INFO XPOD PUBLISH xpodMsg: be147bb3-62cf-46e6-accc-77cdd37823aa, threadId: vrIxGfVqCa4w1Jf50ynQjn///qNjXi5DdA== msgId: mHylWQH4FhUiIQXV/F2YpH///p/woH1mdA== of type: SOCIALMESSAGE to podDistribution list: [1018, 1077] from pod: 1018
#
#
#2017-12-02 00:00:12,297 INFO  [com.symphony.observers.CamelObserverChannel] (Camel (camel-3) thread #66 - xpod://high)    INFO HANDLE CAMEL EXT streamId null messageId Y7B3fFZLhorw4hIUo2VOUX///p/regh8bw== traceId XAHDqI
#
#2017-12-02 05:37:14,935 INFO  [com.symphony.xpod.comm.handlers.LoggingHandler] (Camel (camel-3) thread #96 - xpod://high)    INFO GOT a message: DELIVERYRECEIPT, threadId: vrIxGfVqCa4w1Jf50ynQjn///qNjXi5DdA== messageId 95MzbYQZamGXJlUYNyAbqX///p/sFzMGdA==
#
#

while( <> ) {
  s/[\n\r]//g;
  if( /PUBLISH /  and not /threadId: null/ ) {
    my $id = $_;
    m/type: (\S+)/;
    $type = $1;
    m/msgId: (\S+)/;
    $msgId = $1;
    my $hash = $msgId . "." . $type;
#    print "ADDING $hash\n";
    $ids->{$hash} = 1;
  }

  if( /GOT a message/ and not /threadId: null/ ) {
    m/message: (\S+)/;
    $type = $1;

    m/messageId (\S+)/;
    $msgId = $1;

    my $hash = $msgId . "." . $type;
#    print "REMOVING $hash\n";

    delete $ids->{$hash} if defined $ids->{$hash};

  }
}


foreach my $k (keys %$ids) {
  print $k . "\n";
}
