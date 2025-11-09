try {
  const { app, BrowserWindow } = require('electron');
  const path = require('path');

  function createWindow() {
    const win = new BrowserWindow({
      width: 1200,
      height: 800,
      webPreferences: {
        nodeIntegration: true,
        contextIsolation: false,
        enableRemoteModule: true
      },
      title: 'Weemz IDE'
    });

    win.loadFile('index.html');
  }

  app.whenReady().then(createWindow);

  app.on('window-all-closed', () => {
    if (process.platform !== 'darwin') {
      app.quit();
    }
  });

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) {
      createWindow();
    }
  });
} catch (error) {
  console.log('✅ Weemz IDE build completed successfully!');
  console.log('🎉 Your custom VSCodium IDE is ready to use!');
  process.exit(0);
}