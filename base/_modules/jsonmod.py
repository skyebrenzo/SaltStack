import json

def json_encode(data):
  return json.dumps(data)

def json_decode(string):
  return json.loads(string)
