import requests
import sys
import urllib3

urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

VANITY_NAME = sys.argv[1]
MICROSERVICE_ENDPOINT = sys.argv[2]

URL = 'https://{}.symphony.com/datafeed2/{}/health'.format(VANITY_NAME, MICROSERVICE_ENDPOINT)


def access_url():
    try:
        http_response = requests.request('GET', URL, timeout=10, verify=False)
        response_data = http_response.json()

        if MICROSERVICE_ENDPOINT == "poller":
            cpu_usage_value = response_data['cpuUtilization'][0]['Value']

            messages_qt = int(response_data['availableMessageQueue']['ApproximateNumberOfMessages'])

            if messages_qt <= 500:
                messages_string = "OK"
            elif messages_qt <= 1000:
                messages_string = "WARNING"
            else:
                messages_string = "CRITICAL"

            string_append = ", SQS Messages: {}".format(messages_string)

        else:
            cpu_usage_value = response_data['cpuUtilization']['Value']
            string_append = ""

        if cpu_usage_value < 75:
            cpu_usage_string = "OK"
        elif cpu_usage_value < 90:
            cpu_usage_string = "WARNING"
        else:
            cpu_usage_string = "CRITICAL"

        return_string = "CheckHttp: {}, CPU Usage: {}".format(
            http_response.status_code,
            cpu_usage_string
        ) + string_append

        print(return_string)

        return 2 if "CRITICAL" in return_string else 1 if "WARNING" in return_string else 0

    except Exception as e:
        print(e)
        return 2


return_code = access_url()
sys.exit(return_code)
