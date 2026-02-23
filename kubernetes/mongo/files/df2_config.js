db.podsettings.update(
    { name: 'feature-forwarding-enabled', },
    {
        name: 'feature-forwarding-enabled',
        alias: 'FEATURE_FORWARDING_ENABLED',
        description: 'Messages will be forwarded to 2.0 for the pod',
        type: 'BOOLEAN',
        value: true,
        defaultValue: true,
    },
    { upsert: true, }
);

db.dfv2settings.update(
    { configType: 'podConfig' },
    {
        configType: 'podConfig',
        v2AuthorizeOnPod: true,
        v2ToAllUsers: true,
    },
    { upsert: true, }
);
