// Para pruebas locales la aplicación no transmite datos a internet.
// Para conectar Cloud Firestore: mode='firebase' y completar los datos
// de Configuración del proyecto > Tus aplicaciones > RegistroProductosUVM.
export const settings = {
  mode: 'local',
  firebase: {
    apiKey: 'REEMPLAZAR_API_KEY',
    authDomain: 'REEMPLAZAR.firebaseapp.com',
    projectId: 'REEMPLAZAR_PROJECT_ID',
    appId: 'REEMPLAZAR_APP_ID',
  },
};
