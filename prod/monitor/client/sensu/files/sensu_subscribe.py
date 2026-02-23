#!/usr/bin/python
# -*- coding: utf-8 -*-

import argparse
import json
import traceback

def sensu_subscription(path, name, action='unsubscribe'):
    changed = False

    try:
        config = json.load(open(path))
    except IOError as e:
        if e.errno == 2:  # File not found, non-fatal
            if action == 'unsubscribe':
                print('file did not exist and action is `unsubscribe\'')
                return
        else:
            print(e)
            return
    except ValueError:
        msg = '{path} contains invalid JSON'.format(path=path)
        print(msg)

    if 'client' not in config:
        if action == 'unsubscribe':
            print('`client\' did not exist and action is `unsubscribe\'')
            return
        config['client'] = {}
        changed = True
        print('`client\' did not exist')

    if 'subscriptions' not in config['client']:
        if action == 'unsubscribe':
            print('`client.subscriptions\' did not exist and action is `unsubscribe\'')
            return
        config['client']['subscriptions'] = []
        changed = True
        print('`client.subscriptions\' did not exist')

    if name not in config['client']['subscriptions']:
        if action == 'unsubscribe':
            print('channel subscription was absent')
            return
        config['client']['subscriptions'].append(name)
        changed = True
        #print('channel subscription was absent and action is `subscribe\'')
    else:
        if action == 'unsubscribe':
            config['client']['subscriptions'].remove(name)
            changed = True
            #print('channel subscription was present and action is `unsubscribe\'')

    if changed:
        try:
            open(path, 'w').write(json.dumps(config, indent=2) + '\n')
        except IOError as e:
            print('Failed to write to file %s: %s' % (path, e))

    return changed

def main():
    '''
    Subscribe or unsubscribe from Sensu subscriptions.
    '''

    parser = argparse.ArgumentParser(description='Subscribe, unsubscribe for a given Sensu subscription. Usage: \
             python sensu_subscribe.py --subscription after_symphony_upgrade --path /etc/sensu/conf.d/client.json --action subscribe')
    parser.add_argument('--subscription', help='Subscription name, ex. after_symphony_upgrade')
    parser.add_argument('--path', help='Path to the Sensu configuration file')
    parser.add_argument('--action', help='Action to execute: subscribe or unsubscribe')

    args = parser.parse_args()

    sensu_subscription(args.path, args.subscription, args.action)

if __name__ == '__main__':
  main()
