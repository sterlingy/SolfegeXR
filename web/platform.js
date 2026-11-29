// SolfegeApp platform helpers, evaluated by Godot at startup (web only).
//   window.solfegePlatform.isIOS()                  iPhone/iPad (all iOS browsers are Safari inside)
//   window.solfegePlatform.hasAudioSession()        Safari 16.4+ audio session API
//   window.solfegePlatform.isDesktop()              desktop/laptop browser (main pointer is a mouse/trackpad)
(function () {
  if (window.solfegePlatform) return;
  const P = {};
  P.isIOS = function () {
    const ua = navigator.userAgent || "";
    return /iPhone|iPad|iPod/.test(ua) || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
  };
  // The main pointer is a mouse or trackpad (so touch-screen laptops count),
  // and it isn't a phone, tablet or headset browser.
  P.isDesktop = function () {
    const fine = !!(window.matchMedia && window.matchMedia("(pointer: fine) and (hover: hover)").matches);
    const mobile = /Android|iPhone|iPad|iPod|Mobile|OculusBrowser/i.test(navigator.userAgent || "");
    return fine && !mobile && !P.isIOS();
  };
  P.hasAudioSession = function () {
    return !!navigator.audioSession;
  };
  // iOS mutes web audio with the silent switch on unless the page says it is
  // playback (Safari 16.4+). The mic bridge switches to play-and-record later.
  if (navigator.audioSession) {
    try { navigator.audioSession.type = "playback"; } catch (e) {}
  }
  window.solfegePlatform = P;
})();
