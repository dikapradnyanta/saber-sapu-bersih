-- =====================================================================
-- Saber backend - 008: Poin per periode di papan peringkat warga   (T26)
-- =====================================================================
-- Papan peringkat sekarang membawa poin mingguan dan poin bulanan,
-- supaya tab periode di layar Peringkat Warga punya angka yang benar.
-- Poin dihitung dari log status "Selesai", sama seperti trigger poin.

create or replace view public.papan_peringkat as
select
    p.id,
    p.nama,
    p.poin,
    rank() over (
        order by p.poin desc
    ) as peringkat,
    coalesce(sum(case
        when l.diubah_pada >= now() - interval '7 days'
        then 10
        else 0
    end), 0)::int as poin_mingguan,
    coalesce(sum(case
        when l.diubah_pada >= date_trunc('month', now())
        then 10
        else 0
    end), 0)::int as poin_bulanan
from public.profiles p
left join public.reports r
    on r.pelapor_id = p.id
left join public.report_status_log l
    on l.report_id = r.id
    and l.status_baru = 'Selesai'
where
    p.role = 'warga'
group by
    p.id,
    p.nama,
    p.poin;

revoke all on public.papan_peringkat
from anon, authenticated;

grant select on public.papan_peringkat
to authenticated;
