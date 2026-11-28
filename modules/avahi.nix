{
    config,
    lib,
    ...
}: {
    services.avahi = {
        enable = lib.mkDefault true;
        nssmdns4 = lib.mkDefault true;
        settings.publish = let
            disable-publishing = config.services.avahi.settings.publish.disable-publishing;
        in {
            disable-publishing = lib.mkDefault false;
            disable-user-service-publishing = lib.mkDefault disable-publishing;
            publish-addresses = lib.mkDefault (!disable-publishing);
            publish-domain = lib.mkDefault (!disable-publishing);
            publish-hinfo = lib.mkDefault (!disable-publishing);
            publish-workstation = lib.mkDefault (!disable-publishing);
        };
    };
}
