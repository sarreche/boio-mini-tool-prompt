insert into app_private.ai_providers (
  code,
  name,
  base_url,
  token_env_var,
  is_active
)
values (
  'boio-gateway',
  'Boio AI Gateway',
  'https://boio-ai-gateway.vercel.app/v1/chat/completions',
  'BOIO_AI_GATEWAY_API_KEY',
  true
)
on conflict (code) do update
set name = excluded.name,
    base_url = excluded.base_url,
    token_env_var = excluded.token_env_var,
    is_active = true,
    updated_at = now();

insert into app_private.ai_models (
  provider_id,
  code,
  display_name,
  metadata,
  is_active
)
select
  providers.id,
  'gateway',
  'Boio AI Gateway',
  '{"tier":"managed","type":"chat","public_model":true}'::jsonb,
  true
from app_private.ai_providers as providers
where providers.code = 'boio-gateway'
on conflict (provider_id, code) do update
set display_name = excluded.display_name,
    metadata = excluded.metadata,
    is_active = true,
    updated_at = now();

insert into app_private.model_routing_rules (
  model_id,
  route_code,
  priority,
  is_active
)
select
  models.id,
  'default',
  0,
  true
from app_private.ai_models as models
join app_private.ai_providers as providers
  on providers.id = models.provider_id
where providers.code = 'boio-gateway'
  and models.code = 'gateway'
on conflict (route_code, priority) do update
set model_id = excluded.model_id,
    is_active = true,
    updated_at = now();
