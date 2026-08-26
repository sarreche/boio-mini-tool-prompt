alter table public.subscriptions
  drop constraint if exists subscriptions_provider_check;

alter table public.subscriptions
  drop constraint if exists subscriptions_check;

alter table public.subscriptions
  add constraint subscriptions_provider_check
  check (provider in ('manual', 'gumroad', 'ko-fi'));

alter table public.subscriptions
  add constraint subscriptions_provider_reference_check
  check (
    provider = 'manual'
    or (
      provider in ('gumroad', 'ko-fi')
      and provider_subscription_id is not null
    )
  );
