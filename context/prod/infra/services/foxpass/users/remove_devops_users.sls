copy_passwd:
  file.copy:
    - name: /etc/passwd.back
    - source: /etc/passwd
    - preserve: True

{% for usr in
['roger.fulton',
'srikanta_datta',
'matt_joyce',
'charles_lu',
'charles.lu',
'chris_fabri',
'jerome',
'chris',
'eric',
'oliver',
'jaimeignaciorovirosa',
'nacho',
'emcgough',
'gil',
'cino',
'ankit',
'rfulton',
'emeka',
'sri',
'brad',
'charles',
'dragan',
'ram',
'mjoyce',
'emeka.apugo',
'ramsumanth.ramsetti',
'dragan.blagojevic',
'ankit.jain',
'brad_dietrich',
'roger',
'cinojose',
'emeka_apugo',
'eapugo',
'dragan_blagojevic',
'marco',
'johnathan.phan'
] %}
{{ usr }}:
  user.absent
{% endfor %}


{% for usr in
['roger.fulton',
'srikanta_datta',
'matt_joyce',
'charles_lu',
'charles.lu',
'chris_fabri',
'jerome',
'chris',
'eric',
'oliver',
'cinojose',
'jaimeignaciorovirosa',
'nacho',
'emcgough',
'gil',
'cino',
'ankit',
'rfulton',
'emeka',
'sri',
'brad',
'charles',
'dragan',
'ram',
'mjoyce',
'emeka.apugo',
'ramsumanth.ramsetti',
'dragan.blagojevic',
'ankit.jain',
'brad_dietrich',
'roger',
'emeka_apugo',
'eapugo',
'dragan_blagojevic',
'marco',
'johnathan.phan',
] %}
rename {{ usr }}:
  file.rename:
    - name: /home/{{ usr }}.old
    - source: /home/{{ usr }}
    - force: True
{% endfor %}
