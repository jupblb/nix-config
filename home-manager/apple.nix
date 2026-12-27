{ pkgs, ... }: {
  home.packages = with pkgs; [
    (iosevka-bin.override { variant = "SGr-Iosevka"; })
    (iosevka-bin.override { variant = "SGr-IosevkaTerm"; })
  ];

  targets.darwin = {
    defaults = {
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores     = true;
      };

      "com.apple.dock" = {
        autohide     = true;
        mru-spaces   = false;
        show-recents = false;
      };

      "com.apple.finder" = { FXRemoveOldTrashItems = true; };

      NSGlobalDomain = {
        AppleLanguages           = [ "en" "pl" ];
        AppleLocale              = "en_US";
        AppleMeasurementUnits    = "Centimeters";
        AppleMetricUnits         = true;
        ApplePressAndHoldEnabled = false;
        AppleTemperatureUnit     = "Celsius";
        KeyRepeat                = 2;
        NSWindowResizeTime       = 0.001;

        NSAutomaticCapitalizationEnabled     = false;
        NSAutomaticDashSubstitutionEnabled   = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled  = false;
        NSAutomaticSpellingCorrectionEnabled = false;
      };
    };
  };
}
