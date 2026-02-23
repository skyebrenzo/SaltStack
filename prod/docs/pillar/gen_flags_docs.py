#!/usr/bin/env python
'''
#-----------------------------------------------------------#
Description
  - this script generates docs that describe pillar settings and options flags
  - this script takes 2 input files and writes 2 output files
  - inputs are a 1) list of pillar flags and 2) a dictionary of flag descriptions
  - outputs are 1) CSV and 2) MD documents of these pillar flags
  - you can check into git all input and generated output files
  - but, to update the output docs, run the "flags.sls" state on a salt-master
  - then, copy all the entire dir down to your mac and then check into git
#-----------------------------------------------------------#
'''

import sys, getopt
import yaml

INPUT_DIR = '/srv/salt/prod/docs/pillar/'
OUTPUT_DIR = '/data/docs/pillar'

PILLAR_FLAGS_DICT = 'flags_dict.yaml'
PILLAR_FLAGS_DICT_UPDATED = 'flags_dict_updated.yaml'
PILLAR_FLAGS_FILE = 'flags.txt'
IN_PILLAR_FLAGS_DICT = INPUT_DIR + '/' + PILLAR_FLAGS_DICT
IN_PILLAR_FLAGS_DICT_UPDATED = INPUT_DIR + '/' + PILLAR_FLAGS_DICT_UPDATED
IN_PILLAR_FLAGS_FILE = INPUT_DIR + '/' + PILLAR_FLAGS_FILE

MD_FILE = 'flags.md'
CSV_FILE = 'flags.csv'
OUT_MD_FILE = OUTPUT_DIR + '/' + MD_FILE
OUT_CSV_FILE = OUTPUT_DIR + '/' + CSV_FILE

'''
### Input Functions
'''
def load_flags():
  flags = [line.rstrip('\n') for line in open(IN_PILLAR_FLAGS_FILE)]
  return flags

def load_flag_dictionary():
  with open(IN_PILLAR_FLAGS_DICT) as stream:
    try:
      pillar_defines = yaml.load(stream)
      dict = pillar_defines['flags']
    except yaml.YAMLError as exc:
      print(exc)
  return dict

def update_flag_dictionary(dict, flags):
  for flag in flags:
    if not flag in dict:
      print("Dictionary missing flag: {}, temporarily setting desc to: N/A   (see flags_dict_updated.yaml)".format(flag))
      dict[flag] = {'desc': 'N/A'}
  return dict

'''
### Output Functions
'''
def dump_flag_dictionary(d):
  out_dict = {}
  out_dict['flags'] = d
  with open(IN_PILLAR_FLAGS_DICT_UPDATED, 'w') as outfile:
    outfile.write(yaml.dump(out_dict, default_flow_style=False))

def out_csv(dict, flags):
  with open(OUT_CSV_FILE, 'w') as outfile:
    outfile.write("Flag, Definition\n")
    for flag in flags:
      if flag in dict:
        outfile.write("{}, {}\n".format(flag, dict[flag]['desc']))
      else:
        outfile.write("{}, N/A\n".format(flag))

def out_md(dict, flags):
  with open(OUT_MD_FILE, 'w') as outfile:
    outfile.write("<h1>Flags Definition</h1>\n")
    for flag in flags:
      outfile.write("\n")
      outfile.write("<h2>{}</h2>\n".format(flag))
      if flag in dict:
        outfile.write("{}\n".format(dict[flag]['desc']))
      else:
        outfile.write("N/A\n")

def out_dump(dict, flags):
  print(dict)
  for key, value in dict.items():
    print("{} -> {}".format(key, value['desc']))

def do_work():
  flags = load_flags()
  dict = load_flag_dictionary()
  dict = update_flag_dictionary(dict, flags)
  dump_flag_dictionary(dict)
  out_csv(dict, flags)
  out_md(dict, flags)

def set_io_files():
  global IN_PILLAR_FLAGS_DICT
  global IN_PILLAR_FLAGS_DICT_UPDATED
  global IN_PILLAR_FLAGS_FILE
  global OUT_MD_FILE
  global OUT_CSV_FILE

  IN_PILLAR_FLAGS_DICT = INPUT_DIR + '/' + PILLAR_FLAGS_DICT
  IN_PILLAR_FLAGS_DICT_UPDATED = INPUT_DIR + '/' + PILLAR_FLAGS_DICT_UPDATED
  IN_PILLAR_FLAGS_FILE = INPUT_DIR + '/' + PILLAR_FLAGS_FILE
  OUT_MD_FILE = OUTPUT_DIR + '/' + MD_FILE
  OUT_CSV_FILE = OUTPUT_DIR + '/' + CSV_FILE

def main(argv):
   global INPUT_DIR
   global OUTPUT_DIR
   try:
      opts, args = getopt.getopt(argv,"hi:o:",["idir=","odir="])
   except getopt.GetoptError:
      print 'test.py -i <inputfile> -o <outputfile>'
      sys.exit(2)
   for opt, arg in opts:
      if opt == '-h':
         print 'gen_flags_docs.py -i <input_dir> -o <output_dir>'
         sys.exit()
      elif opt in ("-i", "--idir"):
         INPUT_DIR = arg
      elif opt in ("-o", "--odir"):
         OUTPUT_DIR = arg
   print 'Input dir is:', INPUT_DIR
   print 'Output dir is:', OUTPUT_DIR
   set_io_files()
   do_work()

if __name__ == "__main__":
   main(sys.argv[1:])
