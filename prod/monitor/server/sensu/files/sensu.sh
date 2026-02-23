export PATH=/opt/sensu/embedded/bin:$PATH

export AWS_ACCESS_KEY_ID={{ salt['config.get']('monitoring:server:aws_infra_creds:access_key_id') }}
export AWS_SECRET_ACCESS_KEY={{ salt['config.get']('monitoring:server:aws_infra_creds:secret_access_key') }}
