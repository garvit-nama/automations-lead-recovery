-- Run in Supabase: SQL Editor -> New query -> Run
create table if not exists business_config (
  id int primary key default 1,
  name text, owner_email text, timezone text default 'America/Chicago',
  hours text, services text, faqs text,
  tone text default 'friendly, concise, professional',
  booking_url text, offer text
);
insert into business_config (id,name,owner_email,booking_url,services,hours,faqs,offer)
values (1,'Summit Roofing','YOUR_EMAIL@example.com','https://cal.com/YOUR_USERNAME/free-inspection',
 'Roof repair, full replacement, storm damage inspection, gutters','Mon-Sat 8am-6pm',
 'Free inspections. Licensed and insured. Financing available. Most repairs scheduled within 3 days.','Free roof inspection')
on conflict (id) do nothing;

create table if not exists leads (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz default now(),
  name text, phone text unique, email text, source text, service_interest text,
  consent boolean default false, timezone text,
  status text default 'new',            -- new, contacted, engaged, qualified, booked, lost, cold, opted_out
  cadence_step int default 0, last_contact_at timestamptz, next_touch_at timestamptz,
  qualification jsonb default '{}'::jsonb, opted_out boolean default false, booked_at timestamptz
);
create table if not exists messages (
  id bigint generated always as identity primary key,
  lead_id uuid references leads(id) on delete cascade,
  direction text, channel text, body text, created_at timestamptz default now()
);
create index if not exists leads_due_idx on leads (status, next_touch_at);
create index if not exists messages_lead_idx on messages (lead_id, created_at);
alter table business_config enable row level security;
alter table leads enable row level security;
alter table messages enable row level security;
