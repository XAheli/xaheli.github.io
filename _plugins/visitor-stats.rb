# frozen_string_literal: true

require 'jekyll'
require 'json'
require 'net/http'
require 'uri'

# Pull MapMyVisitors marker data at build time and expose country totals.
module VisitorStats
  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      cfg = site.config['visitor_map'] || {}
      return unless cfg['enabled'] && cfg['id'] && !cfg['id'].to_s.strip.empty?

      id = cfg['id'].to_s
      raw = fetch_widget(id)
      unless raw
        Jekyll.logger.warn 'VisitorStats:', "Could not fetch MapMyVisitors data for #{id}"
        site.data['visitor_stats'] = empty_stats
        return
      end

      site.data['visitor_stats'] = parse_stats(raw)
      countries = site.data['visitor_stats']['countries'] || []
      Jekyll.logger.info 'VisitorStats:',
                         "#{site.data['visitor_stats']['pageviews']} pageviews · #{countries.size} countries"
    end

    def empty_stats
      { 'pageviews' => 0, 'date_range' => nil, 'countries' => [] }
    end

    def fetch_widget(id)
      uri = URI('https://mapmyvisitors.com/widget_call_home.js')
      uri.query = URI.encode_www_form(
        'd' => id,
        'cl' => 'ffffff',
        'w' => 'a',
        't' => 'm',
        'callback' => 'cb'
      )
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 15) do |http|
        req = Net::HTTP::Get.new(uri)
        req['User-Agent'] = 'xaheli.github.io-visitor-stats/1.0'
        http.request(req)
      end
      return nil unless response.is_a?(Net::HTTPSuccess)

      response.body.to_s
    rescue StandardError => e
      Jekyll.logger.warn 'VisitorStats:', e.message
      nil
    end

    def parse_stats(raw)
      pageviews = raw[/(\d+)\s+Pageviews/i, 1]&.to_i || 0
      date_range = raw[%r{(\w+\.?\s+\d+(?:st|nd|rd|th)\s*-\s*\w+\.?\s+\d+(?:st|nd|rd|th))}i, 1]
      date_range = date_range&.gsub('&ndash;', '-')&.gsub(/\s+/, ' ')&.strip

      totals = Hash.new(0)
      raw.scan(/(\d+)\s+visits from ([^"\\]+)/i).each do |count, location|
        country = country_from_location(location)
        next if country.nil? || country.empty?

        totals[country] += count.to_i
      end

      countries = totals
                  .map { |name, visits| { 'name' => name, 'visits' => visits } }
                  .reject { |row| row['name'] == 'Unknown' }
                  .sort_by { |row| [-row['visits'], row['name']] }

      unknown = totals['Unknown'] || 0
      {
        'pageviews' => pageviews,
        'date_range' => date_range,
        'countries' => countries,
        'unknown_visits' => unknown
      }
    end

    def country_from_location(location)
      loc = location.to_s.strip
      return 'Unknown' if loc.empty? || loc =~ /unknown/i
      return loc.split(',').last.strip if loc.include?(',')

      loc
    end
  end
end
