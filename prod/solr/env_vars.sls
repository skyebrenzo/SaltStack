
# Set of common variables for Solr
    {% set solr_pid_file = '/var/run/solr.pid' %}

    {% set solr_root = '/solr' %}
    {% set core_list = [
        { "name": 'directory', "label": "directory" },
        { "name": 'room', "label": "room" },
        { "name": 'socialmessage', "label": "socialmessage" }
    ] %}
    {% set index_searcher = 'org.apache.solr.search.SolrIndexSearcher' %}
    {% set search_handler_id = 'org.apache.solr.handler.component.SearchHandler' %}
    {% set search_handler_type = '/select' %}
    {% set cache_handler = 'org.apache.solr.search.LRUCache' %}
    {% set fast_cache_handler = 'org.apache.solr.search.FastLRUCache' %}
    {% set index_types = [ 'maxDoc', 'numDocs', 'warmupTime' ] %}
    {% set cache_types = [ 'documentCache', 'queryResultCache' ] %}
    {% set fast_cache_types = [ 'fieldValueCache', 'filterCache' ] %}
    {% set cache_metrics = [ 'lookups', 'cumulative_lookups', 'inserts', 'cumulative_inserts', 'evictions', 'cumulative_evictions'  ] %}
    {% set search_metrics = [ 'errors', 'requests', 'timeouts', 'totalTime', 'avgTimePerRequest', 'avgRequestsPerSecond' ] %}