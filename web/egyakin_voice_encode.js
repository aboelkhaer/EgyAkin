/**
 * Web voice notes: the chat API accepts mp3/m4a/aac/ogg but crashes (HTTP 500)
 * on wav. Chrome records PCM wav via the Flutter record package, so we
 * transcode to mp3 with lamejs before upload.
 */
(function (global) {
  'use strict';

  var lameLoading = null;

  function loadLame() {
    if (global.lamejs) return Promise.resolve();
    if (lameLoading) return lameLoading;
    lameLoading = new Promise(function (resolve, reject) {
      var script = document.createElement('script');
      script.src =
        'https://cdnjs.cloudflare.com/ajax/libs/lamejs/1.2.1/lame.min.js';
      script.async = true;
      script.onload = function () {
        resolve();
      };
      script.onerror = function () {
        lameLoading = null;
        reject(new Error('Failed to load lamejs'));
      };
      document.head.appendChild(script);
    });
    return lameLoading;
  }

  function readAscii(view, offset, length) {
    var s = '';
    for (var i = 0; i < length; i++) {
      s += String.fromCharCode(view.getUint8(offset + i));
    }
    return s;
  }

  function parseWav(bytes) {
    var view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    if (readAscii(view, 0, 4) !== 'RIFF' || readAscii(view, 8, 4) !== 'WAVE') {
      throw new Error('Not a WAV file');
    }
    var offset = 12;
    var sampleRate = 44100;
    var numChannels = 1;
    var bitsPerSample = 16;
    var dataOffset = -1;
    var dataSize = 0;
    while (offset + 8 <= view.byteLength) {
      var id = readAscii(view, offset, 4);
      var size = view.getUint32(offset + 4, true);
      var next = offset + 8 + size;
      if (id === 'fmt ') {
        numChannels = view.getUint16(offset + 10, true);
        sampleRate = view.getUint32(offset + 12, true);
        bitsPerSample = view.getUint16(offset + 22, true);
      } else if (id === 'data') {
        dataOffset = offset + 8;
        dataSize = size;
        break;
      }
      offset = next + (size % 2);
    }
    if (dataOffset < 0) throw new Error('WAV has no data chunk');
    if (bitsPerSample !== 16) {
      throw new Error('Only 16-bit WAV is supported');
    }
    var sampleCount = Math.floor(dataSize / 2);
    var samples = new Int16Array(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      samples[i] = view.getInt16(dataOffset + i * 2, true);
    }
    return {
      sampleRate: sampleRate,
      numChannels: numChannels,
      samples: samples,
    };
  }

  function encodePcmToMp3(sampleRate, numChannels, samples) {
    var encoder = new global.lamejs.Mp3Encoder(
      numChannels,
      sampleRate,
      128,
    );
    var block = 1152 * numChannels;
    var parts = [];
    for (var i = 0; i < samples.length; i += block) {
      var slice = samples.subarray(i, Math.min(i + block, samples.length));
      var buf;
      if (numChannels === 1) {
        buf = encoder.encodeBuffer(slice);
      } else {
        var left = new Int16Array(Math.ceil(slice.length / 2));
        var right = new Int16Array(Math.ceil(slice.length / 2));
        for (var s = 0, o = 0; s + 1 < slice.length; s += 2, o++) {
          left[o] = slice[s];
          right[o] = slice[s + 1];
        }
        buf = encoder.encodeBuffer(left, right);
      }
      if (buf.length > 0) parts.push(buf);
    }
    var end = encoder.flush();
    if (end.length > 0) parts.push(end);

    var total = 0;
    for (var p = 0; p < parts.length; p++) total += parts[p].length;
    var out = new Uint8Array(total);
    var pos = 0;
    for (var q = 0; q < parts.length; q++) {
      out.set(parts[q], pos);
      pos += parts[q].length;
    }
    return out;
  }

  /**
   * @param {Uint8Array} wavBytes
   * @returns {Promise<Uint8Array>} mp3 bytes
   */
  function wavToMp3(wavBytes) {
    return loadLame().then(function () {
      var parsed = parseWav(wavBytes);
      return encodePcmToMp3(
        parsed.sampleRate,
        parsed.numChannels,
        parsed.samples,
      );
    });
  }

  global.EgyAkinVoiceEncode = {
    wavToMp3: wavToMp3,
  };
})(window);
