// Ajustes de Node-RED para la plataforma de clase.
// Editor en español, sin ventanas de bienvenida ni avisos de actualización.
module.exports = {
    flowFile: 'flows.json',
    flowFilePretty: true,
    credentialSecret: 'plataforma-agro-clase',
    uiPort: process.env.PORT || 1880,
    lang: 'es-ES',

    telemetry: { enabled: false, updateNotification: false },
    diagnostics: { enabled: false, ui: false },
    runtimeState: { enabled: false, ui: false },

    logging: {
        console: { level: 'info', metrics: false, audit: false }
    },

    editorTheme: {
        tours: false,
        projects: { enabled: false },
        page: { title: 'Procesos · Plataforma agro' },
        header: { title: 'Procesos de la plataforma' },
        codeEditor: { lib: 'monaco' }
    },

    functionExternalModules: false,
    functionTimeout: 0,
    functionGlobalContext: {},
    exportGlobalContextKeys: false,
    debugMaxLength: 2000
};
