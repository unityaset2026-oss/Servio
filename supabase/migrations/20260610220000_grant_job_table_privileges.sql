grant select, insert, update on public.jobs
  to authenticated;

grant select, insert, update, delete on public.offers
  to authenticated;

grant select, insert, update on public.appointments
  to authenticated;

grant select, insert on public.conversations
  to authenticated;

grant select, insert on public.messages
  to authenticated;

grant select, insert on public.notifications
  to authenticated;

grant select, insert, update on public.reviews
  to authenticated;

grant select, insert, update on public.portfolio_items
  to authenticated;

grant select, insert, update, delete on public.media_files
  to authenticated;
