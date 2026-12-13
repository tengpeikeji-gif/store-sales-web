-- 迁移 #3：收款机（来付通）自动日结
-- 收款电脑上的读取程序每几分钟把「当天到现在」的营业汇总写进 pos_daily（一店一天一行）。
-- 管理系统录入页读这张表：自动填各付款方式金额、收银机合计，和手填的不一致标红。
-- 不改 sales_records，店长照旧保存、锁定规则不变。
-- 只新增一张表，可以重复执行。

create table if not exists public.pos_daily (
  business_date date        not null,
  branch        text        not null references public.branches (name),
  data          jsonb       not null default '{}'::jsonb,
  source        text        not null default 'coolroid',
  updated_by    uuid        default auth.uid() references auth.users (id),
  updated_at    timestamptz not null default now(),
  primary key (business_date, branch)
);
alter table public.pos_daily enable row level security;

-- 看：管理员看全部，店长和收款机账号只看本店
drop policy if exists pos_daily_read on public.pos_daily;
create policy pos_daily_read on public.pos_daily for select to authenticated
  using (my_role() = 'admin' or branch = my_branch());

-- 写：只能写本店（收款机专用账号在 user_profiles 里是本店 manager）
drop policy if exists pos_daily_insert on public.pos_daily;
create policy pos_daily_insert on public.pos_daily for insert to authenticated
  with check (my_role() = 'admin' or branch = my_branch());

drop policy if exists pos_daily_update on public.pos_daily;
create policy pos_daily_update on public.pos_daily for update to authenticated
  using (my_role() = 'admin' or branch = my_branch())
  with check (my_role() = 'admin' or branch = my_branch());

-- 不给删除权限（只有在 Supabase 后台能删）
