{#

  Summary: This file defines users to add to salt masters and salt minions

  Details:
    - users can be in one of these lists: devops, sbe, sfe, qa and vendors
    - sbe users and sfe users have sudo on dev machines
    - qa users have sudo on qa machines
    - users can additionally be added to the qa_deputy_users or devops_deputy_users
    - qa_deputy_users have sudo access in qa env
    - devops_deputy_users have sudo access in all envs
    - if an sbe user wants access to qa machines:
         1) add him to sbe_users list
         2) copy that line to qa_deputy_users list

  De-Activating Users:
    - if someone leaves the company:
         1) change the "ACTIVE_USER" to "False"
         2) change the "ENABLE_JUMP_SSH" to "False"
    - no need to remove the line (we want to preserve the UserName/UID/GID info)

  More Info:
     https://perzoinc.atlassian.net/wiki/pages/viewpage.action?pageId=39815163

#}
{% from 'common/env_vars.sls' import env %}
{#                      UID, GID, UNIX_LOGIN, FULL_NAME, ACTIVE_USER, ENABLE_JUMP_SSH #}
{# installed on all machines, primary group is devops with sudo access #}
{% set devops_users = [
                        [ '2501', '2001', 'nacho', 'Ignacio Rovirosa', True, True ],
                        [ '2502', '2001', 'oliver', 'Oliver Rojo', True, True ],
                        [ '2503', '2001', 'tom', 'Tom Cai', False, False ],
                        [ '2504', '2001', 'eric', 'Eric McGough', True, True ],
                        [ '2505', '2001', 'jerome', 'Jerome Park', True, True ],
                        [ '2506', '2001', 'chris', 'Chris Fabri', True, True ],
                        [ '2507', '2001', 'dragan', 'Dragan Blagojevic', True, True ],
                        [ '2508', '2001', 'ram', 'Ramsumanth Ramsetti', True, True ],
                        [ '2509', '2001', 'mmilan', 'Michael Milan', True, True ],
                        [ '2510', '2001', 'mjoyce', 'Matt Joyce', True, True ],
                        [ '3127', '2001', 'marco', 'Marco Eccettuato', False, False ],
                        [ '3137', '2001', 'brad', 'Brad Dietrich', True, True ],
                        [ '2512', '2001', 'emeka', 'Emeka Apugo', True, True ],
                        [ '2513', '2001', 'charles', 'Charles Lu', True, True ],
                        [ '2514', '2001', 'sri', 'Srikanta Datta', True, True ],
                        [ '2515', '2001', 'roger', 'Roger Fulton', True, True ],
                        [ '2516', '2001', 'ankit', 'Ankit Jain', True, True ],
                        [ '2517', '2001', 'cino', 'Cino Jose', True, True ],
                        [ '2518', '2001', 'johnathan', 'Johnathan Phan', True, True ],
                        [ '2519', '2001', 'gil', 'Gil Fliker', True, True ],
                      ] %}

{# installed on all machines, secondary group is devops with sudo access #}
{% set devops_deputy_users = [
                        [ '3101', '2002', 'ivan', 'Ivan Rylach', True, True ],
                        [ '3102', '2002', 'sergey', 'Sergey Stelmakh', False, False ],
                        [ '3104', '2002', 'ariel', 'Ariel Himmelstern', False, False ],
                        [ '3105', '2002', 'paul', 'Paul Pollack', False, False ],
                        [ '3106', '2002', 'greg', 'Greg Puskas', True, True ],
                        [ '3113', '2002', 'tcasey', 'Tim Casey', True, True ],
                        [ '3115', '2002', 'victorc', 'Victor Chang', True, True ],
                        [ '3118', '2002', 'aileen', 'Aileen Kriel', False, False ],
                        [ '3119', '2002', 'calvin', 'Calvin Lei', True, True ],
                        [ '3120', '2002', 'christian', 'Christian Tschudin', True, True ],
                        [ '3122', '2002', 'serkan', 'Serkan Mulayim', False, False ],
                        [ '3123', '2002', 'jon', 'Jon McLachlan', False, False ],
                        [ '3138', '2002', 'lukasz', 'Lukasz Drozdz', True, True ],
                        [ '3140', '2002', 'miroslav', 'Miroslav Gavrilov', True, True ],
                        [ '3142', '2002', 'aliaksandr', 'Aliaksandr Sinkevich', True, True ],
                      ] %}

{# installed only on dev machines #}
{% set sbe_users =    [
                        [ '3101', '2002', 'ivan', 'Ivan Rylach', True, True ],
                        [ '3102', '2002', 'sergey', 'Sergey Stelmakh', False, False ],
                        [ '3103', '2002', 'florin', 'Florin Moisa', True, True ],
                        [ '3104', '2002', 'ariel', 'Ariel Himmelstern', False, False ],
                        [ '3105', '2002', 'paul', 'Paul Pollack', False, False ],
                        [ '3106', '2002', 'greg', 'Greg Puskas', True, True ],
                        [ '3107', '2002', 'heidi', 'Heidi Nolan', False, False ],
                        [ '3109', '2002', 'mike', 'Mike Harmon', True, True ],
                        [ '3110', '2002', 'long', 'Long Zuo', True, True ],
                        [ '3111', '2002', 'byron', 'Byron Zhu', True, True ],
                        [ '3112', '2002', 'aly', 'Aly Tobiasz', True, True ],
                        [ '3113', '2002', 'tcasey', 'Tim Casey', True, True ],
                        [ '3114', '2002', 'mharper', 'Matt Harper', True, True ],
                        [ '3115', '2002', 'victorc', 'Victor Chang', True, True ],
                        [ '3116', '2002', 'piray', 'Piray Sekar', True, True ],
                        [ '3117', '2002', 'jayesh', 'Jayesh Krishnan', True, True ],
                        [ '3118', '2002', 'aileen', 'Aileen Kriel', False, False ],
                        [ '3119', '2002', 'calvin', 'Calvin Lei', True, True ],
                        [ '3120', '2002', 'christian', 'Christian Tschudin', False, False ],
                        [ '3121', '2002', 'kyle', 'Kyle Prager', True, True ],
                        [ '3122', '2002', 'serkan', 'Serkan Mulayim', True, True ],
                        [ '3123', '2002', 'jon', 'Jon McLachlan', False, False ],
                        [ '3124', '2002', 'andrewwnuk', 'Andrew Wnuk', True, True ],
                        [ '3125', '2002', 'hiep', 'Hiep Nguyen', True, True ],
                        [ '3126', '2002', 'saurabh', 'Saurabh Garg', False, False ],
                        [ '3127', '2002', 'marco', 'Marco Eccettuato', False, False],
                        [ '3128', '2002', 'ryan', 'Ryan Dsouza', True, True],
                        [ '3129', '2002', 'woo', 'Seung-Woo Choi', True, True],
                        [ '3130', '2002', 'johann', 'Johann Steinbrecher', True, True],
                        [ '3131', '2002', 'arnaud', 'Arnaud Budkiewicz', True, True],
                        [ '3132', '2002', 'john', 'John Hui', True, True],
                        [ '3133', '2002', 'marturi', 'Matt Arturi', False, False],
                        [ '3134', '2002', 'bliu', 'Benjamin Liu', True, True],
                        [ '3135', '2002', 'annie', 'Annie Lin', True, True ],
                        [ '3136', '2002', 'jignesh', 'Jignesh Katrodiya', True, True ],
                        [ '3138', '2002', 'lukasz', 'Lukasz Drozdz', True, True ],
                        [ '3139', '2002', 'satheesh', 'Satheesh Ramamoorthy', True, True ],
                        [ '3140', '2002', 'miroslav', 'Miroslav Gavrilov', True, True ],
                        [ '3141', '2002', 'jun', 'Jun Guo', True, True ],
                        [ '3142', '2002', 'aliaksandr', 'Aliaksandr Sinkevich', True, True ],
                        [ '5114', '2004', 'kevin', 'Kevin Rojko', True, True ],
                        [ '5118', '2004', 'milly', 'Milly Garifullina', True, True ],
                        [ '5119', '2004', 'bindu', 'Bindu Kakarla', True, True ],
                        [ '5120', '2004', 'anitha', 'Anitha Vaidyanathan', True, True ],
                        [ '5121', '2004', 'oana', 'Oana Somoldoc', True, True ],
                        [ '5122', '2004', 'thiruveni', 'Thiruveni Annam', True, True ],
                        [ '5123', '2004', 'adrian', 'Adrian Zarifis', True, True ],
                        [ '5124', '2004', 'dale', 'Dale Quantz', True, True ],
                        [ '5125', '2004', 'kirk', 'Kirk Yang', True, True ],
                        [ '5126', '2004', 'neal', 'Neal Whittington', True, True ],
                        [ '5127', '2004', 'shital', 'Shital Joshi', True, True ],
                        [ '5102', '2004', 'thansen', 'Tim Hansen', True, True ],
                        [ '5128', '2004', 'ankit', 'Ankit Jain', True, True],
                        [ '5129', '2004', 'rfulton', 'Roger Fulton', True, True],
                        [ '5130', '2004', 'sushil', 'Sushil Shresta', True, True],
                        [ '5131', '2004', 'vishnu', 'Vishnu Narayana', True, True ],
                        [ '5132', '2004', 'pratik.bansal', 'Pratik Bansal', True, True ],
                        [ '5133', '2004', 'margot', 'Margot Le Rouzic', True, True ],
                        [ '5134', '2004', 'jocelyne', 'Jocelyne Boun', True, True ],
                        [ '5141', '2004', 'jared', 'Jared Rade', True, True ],
                        [ '5142', '2004', 'daniel', 'Daniel Ferreira Monteiro Alves', True, True ],
                        [ '5153', '2004', 'bruce', 'Bruce Skingle', True, True ],
                        [ '5154', '2004', 'Andreas', 'andreas.lindvall', True, True ],
                        [ '5155', '2004', 'Bertil', 'Bertil Jeppsson', True, True ],
                        [ '5156', '2004', 'Olof', 'Olof Kallander', True, True ],
                        [ '5157', '2004', 'benjamin', 'Benjamin Barreto', True, True ],
                        [ '5158', '2004', 'sathish', 'Sathish Chindarankandy', True, True ],
                        [ '5159', '2004', 'cristiadu', 'cristiano faustino', True, True ],
                        [ '5160', '2004', 'glen', 'Glen Anderson', True, True],
                        [ '5161', '2004', 'deepak.subramanian', 'Deepak Subramanian', True, True],
                        [ '5162', '2004', 'leonardo', 'Leonardo Cabral', True, True],
                      ] %}

{# installed only on dev machines #}
{% set sfe_users =    [
                        [ '4101', '2003', 'matt', 'Matt Slipper', False, False ],
                        [ '4102', '2003', 'xiaoyu.zhang', 'Xiaoyu Zhang', True, True ],
                      ] %}

{# installed only on qa machines #}
{% set qa_users =     [
                        [ '5101', '2004', 'jimmy', 'Jimmy Uen', True, True ],
                        [ '5102', '2004', 'thansen', 'Tim Hansen', True, True ],
                        [ '5109', '2004', 'annie', 'Annie Lin', True, True ],
                        [ '5110', '2004', 'jignesh', 'Jignesh Katrodiya', False, False ],
                        [ '5111', '2004', 'jignesh', 'Jignesh Katrodiya', True, True ],
                        [ '5114', '2004', 'kevin', 'Kevin Rojko', True, True ],
                        [ '5118', '2004', 'milly', 'Milly Garifullina', True, True ],
                        [ '5119', '2004', 'bindu', 'Bindu Kakarla', True, True ],
                        [ '5120', '2004', 'anitha', 'Anitha Vaidyanathan', True, True ],
                        [ '5121', '2004', 'oana', 'Oana Somoldoc', True, True ],
                        [ '5122', '2004', 'thiruveni', 'Thiruveni Annam', True, True ],
                        [ '5123', '2004', 'adrian', 'Adrian Zarifis', True, True ],
                        [ '5124', '2004', 'dale', 'Dale Quantz', True, True ],
                        [ '5153', '2004', 'bruce', 'Bruce Skingle', True, True ],
                      ] %}

{# installed only on qa machines #}
{% set qa_deputy_users =     [
                        [ '3105', '2002', 'paul', 'Paul Pollack', False, False ],
                        [ '3106', '2002', 'greg', 'Greg Puskas', True, True ],
                        [ '3109', '2002', 'mike', 'Mike Harmon', True, True ],
                        [ '3118', '2002', 'aileen', 'Aileen Kriel', False, False ],
                        [ '3119', '2002', 'calvin', 'Calvin Lei', True, True ],
                        [ '3125', '2002', 'hiep', 'Hiep Nguyen', True, True ],
                        [ '3129', '2002', 'woo', 'Seung-Woo Choi', True, True],
                        [ '3140', '2002', 'miroslav', 'Miroslav Gavrilov', True, True ],
                        [ '3142', '2002', 'aliaksandr', 'Aliaksandr Sinkevich', True, True ],
                        [ '6143', '2005', 'renato', 'Renato Beserra Sousa - Daitan', True, True],
                        [ '6144', '2005', 'marcus', 'Marcus Paulo da Silva Botelho - Daitan', True, True],
                        [ '5132', '2004', 'pratik', 'Pratik Bansal', True, True ],
                        [ '5135', '2004', 'byron', 'Byron Zhu', True, True ],
                        [ '5136', '2004', 'charles.guilhermo', 'Charles Guilhermo Kilesse', True, True ],
                        [ '5137', '2004', 'atila', 'Atila Moretto', True, True ],
                        [ '5138', '2004', 'cleber', 'Cleber Baldan Jr.', True, True ],
                        [ '5139', '2004', 'felipe', 'Felipe Alves', True, True ],
                        [ '5140', '2004', 'shital', 'Shital Joshi', True, True ],
                        [ '5141', '2004', 'sathish', 'Sathish Chindarankan', True, True ],
                        [ '5142', '2004', 'bruno', 'Bruno Barbosa', True, True ],
                        [ '5143', '2004', 'almeida', 'Thiago Machado de Almeida', True, True ],
                        [ '5144', '2004', 'ramon', 'Ramon Medeiros', True, True ],
                        [ '5145', '2004', 'jeremias', 'Jeremias Santos', True, True ],
                        [ '5146', '2004', 'monica', 'Monica Cachoni', True, True ],
                        [ '5147', '2004', 'guilherme', 'Guilherme Jaccoud', True, True ],
                        [ '5148', '2004', 'arthur', 'Arthur Guerra', True, True ],
                        [ '5149', '2004', 'rodolfo', 'Rodolfo Barcelar', True, True ],
                        [ '5150', '2004', 'brenno', 'Brenno Candido', True, True ],
                        [ '5151', '2004', 'thiago', 'Thiago Cangussu de Castro Gomes', True, True ],
                        [ '5152', '2004', 'anselmo', 'Anselmo Pfeifer', True, True ],
                        [ '5154', '2005', 'luis', 'Luis Barbosa', True, True],
                        [ '5155', '2004', 'satheesh', 'Satheesh Ramamoorthy', True, True],
                        [ '5156', '2004', 'long', 'Long Zuo', True, True],
                        [ '5157', '2004', 'alexandre', 'Alexandre Desouza', True, True],
                        [ '5158', '2004', 'Ba', 'Ba Ton', True, True],
                        ] %}

{# installed only on dev machines #}
{% set vendors_users = [
                        [ '6102', '2005', 'daitan', 'Daitan Team', False, False ],
                        [ '6104', '2005', 'alex', 'Alex Zanetti Lima', False, False],
                        [ '6108', '2005', 'alexlima', 'Alex Zanetti Lima - Daitan', False, False],
                        [ '6115', '2005', 'rparavia', 'Rafael Paravia - Daitan', True, True],
                        [ '6116', '2005', 'laraujo', 'Lauro Araujo - Daitan', True, True],
                        [ '6117', '2005', 'rsousa', 'Renato Beserra Sousa - Daitan', True, True],
                        [ '6118', '2005', 'ppires', 'Paulo Pires - Daitan', True, True],
                        [ '6119', '2005', 'arsouza', 'Alexandre Souza - Daitan', True, True],
                        [ '6132', '2005', 'brenno', 'Brenno Candido - Daitan', True, True],
                        [ '6142', '2005', 'diego', 'Diego Ragazzi Rondon - Daitan', True, True],
                        [ '6143', '2005', 'renato', 'Renato Beserra Sousa - Daitan', True, True],
                        [ '6144', '2005', 'marcus', 'Marcus Paulo da Silva Botelho - Daitan', True, True],
                        [ '6151', '2005', 'juan.botiva', 'Juan Diego Botiva', True, True],
                        [ '6157', '2005', 'thiago', 'Thiago Cangussu de Castro Gomes', True, True],
                        [ '6156', '2005', 'anselmo', 'Anselmo Pfeifer', True, True],
                        [ '6173', '2005', 'guilherme', 'Guilherme Jaccoud', True, True],
                        [ '6176', '2005', 'arthur', 'Arthur Guerra', True, True],
                        [ '6179', '2005', 'rodolfo', 'Rodolfo Barcelar', True, True],
                        [ '6180', '2005', 'Camilo', 'Camilo Moreira', True, True],
                        [ '8200', '2005', 'alexandre', 'Alexandre Desouza', True, True],
                        [ '8202', '2005', 'luis', 'Luis Barbosa', True, True],
                        [ '8203', '2005', 'fabio', 'Fabio Ribeiro', True, True],
                       ] %}

{% if env == 'dev' %}
{% set users = sbe_users|list + sfe_users|list + vendors_users|list %}
{% elif env == 'qa' %}
{% set users = qa_users|list + qa_deputy_users|list %}
{% else %}
{% set users = [] %}
{% endif %}

{% set gid_devops = 2001 %}
{% set gid_sbe = 2002 %}
{% set gid_sfe = 2003 %}
{% set gid_qa = 2004 %}
{% set gid_vendors = 2005 %}
{% set gid_services = 2101 %}
