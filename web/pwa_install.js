// Captures PWA install prompt for ScholarPath Flutter web.
window.scholarPathDeferredPrompt = null;

window.addEventListener('beforeinstallprompt', function (e) {
  e.preventDefault();
  window.scholarPathDeferredPrompt = e;
  window.dispatchEvent(new CustomEvent('scholarpath-pwa-ready'));
});

window.scholarPathCanInstallPwa = function () {
  return !!window.scholarPathDeferredPrompt;
};

window.scholarPathPromptPwa = async function () {
  var prompt = window.scholarPathDeferredPrompt;
  if (!prompt) return false;
  prompt.prompt();
  var choice = await prompt.userChoice;
  window.scholarPathDeferredPrompt = null;
  return choice.outcome === 'accepted';
};
