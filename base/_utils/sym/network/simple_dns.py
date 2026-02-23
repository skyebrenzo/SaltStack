import dns.resolver

resolvers = {
    'internal': dns.resolver.Resolver(),
    'external': dns.resolver.Resolver(),
}
resolvers['external'].nameservers = ['1.1.1.1']


def get_cnames(domain, resolver='external'):
    resolver = resolvers[resolver]
    try:
        return sorted([a.to_text() for a in resolver.query(domain, 'CNAME')])
    except (dns.resolver.NXDOMAIN, dns.resolver.NoAnswer, Exception) as e:
        return []


def get_a(domain, resolver='external'):
    resolver = resolvers[resolver]
    try:
        return sorted([a.to_text() for a in resolver.query(domain, 'A')])
    except (dns.resolver.NXDOMAIN, dns.resolver.NoAnswer, Exception) as e:
        return []


def get_dns_info(domain):
    dns_info = {
        zone: {
            'CNAME': get_cnames(domain, zone),
            'A': get_a(domain, zone)
        } for zone in resolvers
    }
    return dns_info
