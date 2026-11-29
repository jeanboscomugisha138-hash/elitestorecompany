REVOKE SELECT ON public.site_settings FROM anon;

DROP POLICY IF EXISTS "Anyone can read site settings" ON public.site_settings;

CREATE POLICY "Authenticated users can read allowed site settings"
  ON public.site_settings
  FOR SELECT
  TO authenticated
  USING (
    public.has_role((SELECT auth.uid()), 'admin'::public.app_role)
    OR (
      (SELECT auth.uid()) IS NOT NULL
      AND key = ANY (ARRAY[
        'payment_phone',
        'payment_name',
        'whatsapp_group_url',
        'customer_service_url',
        'telegram_admin_url',
        'telegram_group_url',
        'telegram_meeting_url',
        'min_deposit',
        'max_deposit',
        'min_withdraw',
        'min_withdraw_first',
        'max_withdraw',
        'withdraw_start_hour',
        'withdraw_end_hour',
        'withdraw_fee_percent',
        'announcements'
      ])
    )
  );

DROP POLICY IF EXISTS "Signed-in users can read app files" ON storage.objects;

CREATE POLICY "Admins and file owners can read app files"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'app-files'
    AND (
      owner_id = (SELECT auth.uid()::text)
      OR public.has_role((SELECT auth.uid()), 'admin'::public.app_role)
    )
  );