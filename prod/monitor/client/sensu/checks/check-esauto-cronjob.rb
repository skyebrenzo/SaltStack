#! /usr/bin/env ruby
#
#   check-tail
#
# DESCRIPTION:
#   This plugin checks is modified over sensu-plugin check-tail. 
#   For daily ES cronjob, this plugin will check the existence of 
#   the log file of previous day to detect if the previous day es
#   cronjob had been executed
#
#   For any periodical ES cronjob, this plugin will check the existence of 
#   the log file of previous period time value to detect if the previous 
#   es cronjob had been executed
#
# OUTPUT:
#   plain text
#
# PLATFORMS:
#   Linux, BSD
#
# DEPENDENCIES:
#   gem: sensu-plugin
#
# USAGE:
#   #YELLOW
#
# NOTES:
#
# LICENSE:
#   Copyright 2014 Sonian, Inc. and contributors. <support@sensuapp.org>
#   Released under the same terms as Sensu (the MIT license); see LICENSE
#   for details.
#

require 'sensu-plugin/check/cli'
require 'fileutils'

class Tail < Sensu::Plugin::Check::CLI

  option :project,
         description: 'project name',
         short: '-p PROJECT',
         long: '--project PROJECT'

  option :period,
         description: 'running period',
         short: '-p PERIOD',
         long: '--period PERIOD'

  option :pattern,
         description: 'Pattern to search for',
         short: '-P PAT',
         long: '--pattern PAT'

  def cat_file(file)
    `cat #{file} || 1}`
  end

  def pattern_match?(file)
    !!cat_file(file).match(config[:pattern]) 
  end

  def run
    
    unknown 'No project specified' unless config[:project]
    unknown 'No period specified' unless config[:period]
    unknown 'No pattern specified' unless config[:pattern]

    log_root = "/var/log"
    ret = true
    ret_err = ''

    log_filepath = log_root + "/" + config[:project] + "/" + config[:period] 

    if config[:period] == 'daily'
       current_period_value = `date +%Y-%j`.chomp
    elsif config[:period] == 'weekly'
       current_period_value = `date +%Y-%W`.chomp
    elsif config[:period] == 'monthly'
       current_period_value = `date +%Y-%m`.chomp
     else
       current_period_value = 'No-Period-Value'
       ret_err = " invalid period \n"
       ret = false
    end

    file_fullpath = log_filepath + "/" + current_period_value + ".log"
    if !File.exist?(file_fullpath)
       ret_err += config[:period] + " " + config[:project] + " was not triggered for " + current_period_value + "\n"
       ret = false
    else
       if !pattern_match?(file_fullpath)
          ret_err += "the expected result \"" + config[:pattern] + "\" is not found in previous " + config[:period] + " " + config[:project] + " (" + current_period_value + ") at host " + `hostname`.chomp + "\n"
          ret = false
       end
    end

    if ret
       ok "Current " + config[:period] + '(' + current_period_value + ') '  + config[:project] + " from host " + `hostname`.chomp + " was triggered as scheduled "
    else
       critical ret_err
    end
  end
end
