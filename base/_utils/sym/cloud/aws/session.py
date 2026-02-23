import boto3


class Session:
    def __init__(self, profile, region):
        self.session = boto3.Session(profile_name=profile, region_name=region)
        self.profile = profile
        self.region = region

    def get_profile(self):
        return self.profile

    def get_region(self):
        return self.region

    def get_account_id(self):
        return self.session.client('sts').get_caller_identity().get('Account')

    def get_account_name(self):
        return self.session.client('iam').list_account_aliases()['AccountAliases'][0]

    def get_elb_client(self):
        if 'elb_client' not in self.__dict__:
            self.elb_client = self.session.client('elb')
        return self.elb_client

    def get_elbv2_client(self):
        if 'elbv2_client' not in self.__dict__:
            self.elbv2_client = self.session.client('elbv2')
        return self.elbv2_client

    def get_acm_client(self):
        if 'acm_client' not in self.__dict__:
            self.acm_client = self.session.client('acm')
        return self.acm_client

    def get_iam_client(self):
        if 'iam_client' not in self.__dict__:
            self.iam_client = self.session.client('iam')
        return self.iam_client

    def get_iam_resource(self):
        if 'iam_resource' not in self.__dict__:
            self.iam_resource = self.session.resource('iam')
        return self.iam_resource
