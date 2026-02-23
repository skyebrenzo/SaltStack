from urllib2 import urlopen
from urllib2 import HTTPError
from urllib2 import URLError
import sys


def access(podName, domainName, service):
    try:
        webUrl = urlopen('https://%s.%s.com/rtc/%s/debug/health' % (podName, domainName, service), None, 15)
        if webUrl.getcode() == 200:
            print("%d" % webUrl.getcode())
            return 0
        else:
            print("%d" % webUrl.getcode())
            return 1
    except HTTPError as error:
        print(error)
        return 2
    except URLError as error:
        print(error)
        return 2


code = access(sys.argv[1], sys.argv[2], sys.argv[3])
sys.exit(code)
