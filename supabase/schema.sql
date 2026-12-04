-- County Procurement Portal database schema
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  company_name text,
  contact_name text,
  email text,
  phone text,
  uei text,
  dba text, business_structure text, year_established integer, website text,
  street_address text, city text, state text, zip text, contact_title text, alternate_contact text,
  cage text, ein text, sam_status text, sam_expiry date, naics_codes text, industry_codes text,
  certifications text[], certifying_agency text, other_certifications text, service_categories text[],
  capabilities text, service_area text, employee_range text, project_size_range text,
  annual_revenue_range text, past_performance text, references_text text, license_numbers text,
  insurance_status text, bonding_capacity text, safety_compliance text,
  role text not null default 'vendor' check (role in ('vendor','admin')),
  status text not null default 'pending' check (status in ('pending','approved','suspended')),
  created_at timestamptz not null default now()
);

create table if not exists public.opportunities (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  solicitation_number text,
  department text,
  description text,
  posted_date date,
  closing_date date,
  contract_type text,
  naics_code text,
  document_url text,
  status text not null default 'Open' check (status in ('Open','Closed','Awarded','Cancelled')),
  created_at timestamptz not null default now()
);

-- Additive migration for installations created with the earlier starter schema.
alter table public.profiles
 add column if not exists dba text, add column if not exists business_structure text,
 add column if not exists year_established integer, add column if not exists website text,
 add column if not exists street_address text, add column if not exists city text,
 add column if not exists state text, add column if not exists zip text,
 add column if not exists contact_title text, add column if not exists alternate_contact text,
 add column if not exists cage text, add column if not exists ein text,
 add column if not exists sam_status text, add column if not exists sam_expiry date,
 add column if not exists naics_codes text, add column if not exists industry_codes text,
 add column if not exists certifications text[], add column if not exists certifying_agency text,
 add column if not exists other_certifications text, add column if not exists service_categories text[],
 add column if not exists capabilities text, add column if not exists service_area text,
 add column if not exists employee_range text, add column if not exists project_size_range text,
 add column if not exists annual_revenue_range text, add column if not exists past_performance text,
 add column if not exists references_text text, add column if not exists license_numbers text,
 add column if not exists insurance_status text, add column if not exists bonding_capacity text,
 add column if not exists safety_compliance text;

alter table public.profiles enable row level security;
alter table public.opportunities enable row level security;

-- Profile records are readable by their owner and admins; vendor approvals are admin-only.
create or replace function public.is_portal_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;

create table if not exists public.vendor_documents (
 id uuid primary key default gen_random_uuid(),
 vendor_id uuid not null references public.profiles(id) on delete cascade,
 document_type text not null, file_path text not null, file_name text not null,
 uploaded_at timestamptz not null default now()
);
alter table public.vendor_documents enable row level security;
create policy "Vendors can view their own document records" on public.vendor_documents for select to authenticated
 using (vendor_id=auth.uid() or public.is_portal_admin());
create policy "Vendors can add their own document records" on public.vendor_documents for insert to authenticated
 with check (vendor_id=auth.uid());
create policy "Admins can manage document records" on public.vendor_documents for all to authenticated
 using (public.is_portal_admin()) with check (public.is_portal_admin());

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('vendor-documents','vendor-documents',false,10485760,
 array['application/pdf','application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document','image/jpeg','image/png'])
on conflict (id) do nothing;
create policy "Vendors upload documents to their own folder" on storage.objects for insert to authenticated
 with check (bucket_id='vendor-documents' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "Vendors and admins view verification documents" on storage.objects for select to authenticated
 using (bucket_id='vendor-documents' and ((storage.foldername(name))[1]=auth.uid()::text or public.is_portal_admin()));

create policy "Users can view own profile or admins view all"
on public.profiles for select to authenticated
using (id=auth.uid() or public.is_portal_admin());

create policy "Users can create own vendor profile"
on public.profiles for insert to authenticated
with check (id=auth.uid() and role='vendor' and status='pending');

create policy "Admins can update profiles"
on public.profiles for update to authenticated
using (public.is_portal_admin()) with check (public.is_portal_admin());

create policy "Approved vendors and admins can view opportunities"
on public.opportunities for select to authenticated
using (
  public.is_portal_admin() or exists(
    select 1 from public.profiles p
    where p.id=auth.uid() and p.status='approved'
  )
);

create policy "Admins can insert opportunities"
on public.opportunities for insert to authenticated
with check (public.is_portal_admin());

create policy "Admins can update opportunities"
on public.opportunities for update to authenticated
using (public.is_portal_admin()) with check (public.is_portal_admin());

create policy "Admins can delete opportunities"
on public.opportunities for delete to authenticated
using (public.is_portal_admin());

-- Create a profile automatically after a successful Supabase Auth signup.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.profiles(
    id,company_name,contact_name,email,phone,uei,dba,business_structure,year_established,website,
    street_address,city,state,zip,contact_title,alternate_contact,cage,ein,sam_status,sam_expiry,
    naics_codes,industry_codes,certifications,certifying_agency,other_certifications,service_categories,
    capabilities,service_area,employee_range,project_size_range,annual_revenue_range,past_performance,
    references_text,license_numbers,insurance_status,bonding_capacity,safety_compliance
  ) values (
    new.id,new.raw_user_meta_data->>'company',new.raw_user_meta_data->>'contact',new.email,
    new.raw_user_meta_data->>'phone',new.raw_user_meta_data->>'uei',new.raw_user_meta_data->>'dba',
    new.raw_user_meta_data->>'structure',nullif(new.raw_user_meta_data->>'year','')::integer,
    new.raw_user_meta_data->>'website',new.raw_user_meta_data->>'address',new.raw_user_meta_data->>'city',
    new.raw_user_meta_data->>'state',new.raw_user_meta_data->>'zip',new.raw_user_meta_data->>'title',
    new.raw_user_meta_data->>'alternate',new.raw_user_meta_data->>'cage',new.raw_user_meta_data->>'ein',
    new.raw_user_meta_data->>'samStatus',nullif(new.raw_user_meta_data->>'samExpiry','')::date,
    new.raw_user_meta_data->>'naics',new.raw_user_meta_data->>'codes',
    array(select jsonb_array_elements_text(coalesce(new.raw_user_meta_data->'certifications','[]'::jsonb))),
    new.raw_user_meta_data->>'certAgency',new.raw_user_meta_data->>'otherCerts',
    string_to_array(coalesce(new.raw_user_meta_data->>'services',''),'|'),new.raw_user_meta_data->>'capabilities',
    new.raw_user_meta_data->>'serviceArea',new.raw_user_meta_data->>'employees',new.raw_user_meta_data->>'projectSize',
    new.raw_user_meta_data->>'revenue',new.raw_user_meta_data->>'pastPerformance',new.raw_user_meta_data->>'references',
    new.raw_user_meta_data->>'licenses',new.raw_user_meta_data->>'insurance',new.raw_user_meta_data->>'bonding',
    new.raw_user_meta_data->>'safety'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- After creating your first account, promote it to administrator in Supabase SQL Editor:
-- update public.profiles set role='admin', status='approved' where email='YOUR_ADMIN_EMAIL';
