FROM infra-repo-dev.symphony.com:6555/sym/centos-jdk:v1.7
#PERFORM ALL ROOT USER RELATED ACTIVITIES FIRST

RUN yum -y install wget && \
yum -y install gem && \
yum -y install git

#################################### ADD NON ROOT USER ####################################
RUN useradd -rms /bin/bash esdlogstash && \
usermod -L esdlogstash
ENV ESDLHOME /opt
RUN chmod 757 $ESDLHOME
WORKDIR $ESDLHOME
USER esdlogstash
#######################################INSTALL JRUBY#######################################

RUN wget https://s3.amazonaws.com/jruby.org/downloads/9.1.2.0/jruby-bin-9.1.2.0.tar.gz && \
 tar -xf jruby-bin-9.1.2.0.tar.gz && \
 rm jruby-bin-9.1.2.0.tar.gz
ENV PATH $ESDLHOME/jruby-9.1.2.0/bin:$PATH

###################################INSTALL LOGSTASH ########################################

WORKDIR $ESDLHOME
RUN wget https://download.elastic.co/logstash/logstash/logstash-all-plugins-2.3.4.tar.gz && \
tar -xf logstash-all-plugins-2.3.4.tar.gz && \
rm logstash-all-plugins-2.3.4.tar.gz

####################### INSTALLING LOGSTASH INPUT DYNAMODB #################################

RUN git clone https://github.com/awslabs/logstash-input-dynamodb.git
WORKDIR logstash-input-dynamodb
RUN sed -i '/logstash-core/ s/2\.0\.0/3\.0\.0/' logstash-input-dynamodb.gemspec
RUN sed -i '/org.apache.httpcomponents:httpcore/ s/4\.3\.3/4\.4\.5/' logstash-input-dynamodb.gemspec
RUN sed -i '/org.apache.httpcomponents:httpcore/ s/4\.3\.3/4\.4\.5/' logstash-input-dynamodb.gemspec
RUN sed -i '/org.apache.httpcomponents:httpclient/ s/4\.3\.6/4\.5\.2/' logstash-input-dynamodb.gemspec

RUN jruby -S gem install bundler
RUN jruby -J-Xmx1024M -S gem install logstash-core
RUN jruby -J-Xmx2048M -S bundle install
WORKDIR $ESDLHOME/logstash-2.3.4
RUN echo "gem \"logstash-input-dynamodb\", :path => \"$ESDLHOME/logstash-input-dynamodb\"" >> Gemfile

####################### INSTALLING LOGSTASH FILTER DYNAMODB #################################

WORKDIR $ESDLHOME
RUN git clone https://github.com/mantika/logstash-filter-dynamodb.git
WORKDIR $ESDLHOME/logstash-2.3.4
RUN echo "gem \"logstash-filter-dynamodb\", :path => \"$ESDLHOME/logstash-filter-dynamodb\""  >> Gemfile

####################### INSTALLING LOGSTASH OUTPUT DYNAMODB #################################
WORKDIR $ESDLHOME
RUN git clone https://github.com/awslabs/logstash-output-amazon_es.git
WORKDIR $ESDLHOME/logstash-output-amazon_es
RUN gem build logstash-output-amazon_es.gemspec
RUN $ESDLHOME/logstash-2.3.4/bin/logstash-plugin install logstash-output-amazon_es-1.0-java.gem

###########################################################################################

WORKDIR $ESDLHOME
RUN $ESDLHOME/logstash-2.3.4/bin/logstash-plugin install --no-verify
ENV PATH $ESDLHOME/logstash-2.3.4/bin:$PATH
#ENTRYPOINT ["logstash", "-f", "/logstashconf/logstash-dynamodb.conf"]
USER root
RUN chmod 755 $ESDLHOME