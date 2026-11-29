package com.negocio.analitica.desktop;

import javafx.application.Application;

/** Stable entry point for packaged desktop launchers. */
public final class AkronLauncher {
    private AkronLauncher() {
    }

    public static void main(String[] args) {
        Application.launch(AkronDesktopApplication.class, args);
    }
}
