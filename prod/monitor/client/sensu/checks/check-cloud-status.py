import requests
from urllib2 import HTTPError
from urllib2 import URLError
import sys

AWS_STATUS_ENDPOINT = 'http://status.aws.amazon.com/data.json'
GCE_STATUS_ENDPOINT = 'https://status.cloud.google.com/incidents.json'


def access(cloud_provider):
    if cloud_provider == "aws":
        try:
            aws_response = requests.request('GET', AWS_STATUS_ENDPOINT, timeout=15)
            if aws_response.json()['current']:
                resolved_output_string = ""
                unresolved_output_string = ""
                for i in aws_response.json()['current']:
                    if "[RESOLVED]" not in i['summary']:
                        unresolved_output_string += " | " + i["summary"]
                    else:
                        resolved_output_string += " | " + i["summary"]
                if not unresolved_output_string == "":
                    print(unresolved_output_string)
                    return 2
                else:
                    print(resolved_output_string)
                    return 1
            else:
                print("No incidents at the moment")
                return 0
        except HTTPError as error:
            print(error)
            return 2
        except URLError as error:
            print(error)
            return 2

    elif cloud_provider == "gce":
        try:
            gce_response = requests.request('GET', GCE_STATUS_ENDPOINT, timeout=15)
            for i in gce_response.json():
                if not i['end']:
                    print(i['external_desc'])
                    return 2
            print("No incidents detected at the moment")
            return 0
        except HTTPError as error:
            print(error)
            return 2
        except URLError as error:
            print(error)
            return 2


return_code = access(sys.argv[1])
sys.exit(return_code)