# Mashbox website

The words the site uses. They are the app's own (Mashbox's `GLOSSARY.md`), so what a visitor reads here is what
they will see in the app. Use these, not the _Avoid_ ones.

**360° video**:
A video whose frame is the whole sphere, mono only. Written with the degree sign.
_Avoid_: VR video, spherical video, panorama

**Filter**:
A named image effect, such as chalk, graphite, manga, oil daub or mosaic.
_Avoid_: Effect, shader, look

**Filter chain**:
The ordered list of filters applied to a video; each filter can be switched off without being removed.
_Avoid_: Stack, pipeline

**Filter range**:
A stretch of the recording that limits one filter to that stretch.
_Avoid_: Selection, filter timeline, effect clip

**Region**:
An area drawn by hand that either confines the filter chain to itself or protects itself from it.
_Avoid_: Selection, mask

**Region mode**:
"Filter inside" or "keep original". Keep original always wins where regions overlap.
_Avoid_: Unfiltered area, protect mode

**Keyframe**:
A recorded position and size at a moment in the video, for a region or a flat view; values between keyframes are
interpolated.

**Trim**:
The one in/out range of the recording that is kept.
_Avoid_: Cut, clip, crop

**Flat view**:
A 2D video cut from a 360° video by aiming a virtual camera.
_Avoid_: Flat cut, 2D cut, crop, reframe

**Audio range**:
A stretch of the recording, set by hand, whose sound is muted, replaced by a bleep or voice-disguised.
_Avoid_: Audio mask, redaction

**Voice disguise**:
Changing the voice quality of an audio range while keeping words, timing and intonation. Makes a speaker harder to
recognise; it does not reliably anonymise. Mute and bleep are the safe modes.
_Avoid_: Anonymise voice, voice changer

**Proxy**:
A low-resolution copy used only for playback in the preview. An export always reads the original.
_Avoid_: Preview file, low-res copy

**Project**:
Everything set up for one recording, saved as a project file (`.mashbox`).
_Avoid_: Session, document, timeline

**Preset**:
A project without its video, trim, audio ranges and filter ranges, saved to be put on another recording.
_Avoid_: Template, profile

## Wording of the site itself

**Download**:
Since 2026-12-14 the installers are public (Jacob's decision; before that, from 2026-12-04, access was by request and the link went out by e-mail). They are a GitHub Release of this repository, and the site links `releases/latest`. The call to action is "Download" and it leads to `access.html` first (the file name is kept because e-mails sent earlier link to it), which says what to expect; only that page links to GitHub. Never "free" (the terms of use say nothing about price), never "supported", never "install now" without the unsigned warning nearby. The release's automatic "Source code" archives are this website, not Mashbox, and the download page says so.
_Avoid_: Get access, Ask for access, on request

**Contact**:
The form at the end of the front page and the About page, and the address. It is for questions, problems and feedback, not for asking permission to use Mashbox.

**Roadmap**:
The page `roadmap.html`: being worked on, planned, not decided, and in the early release. Items are plans, never
promises or dates. Suggestions and votes are in GitHub Discussions, category "Ideas"; say "suggest a feature" and
"vote", and say that posting or voting needs a GitHub account and is public.
_Avoid_: Coming soon, will be released, feature requests

**Recording**:
The video file the user opens. "Video" is fine in general text.

**Anonymise**:
Used for what the filter chain, regions, mute and bleep do to a picture or a sound. Never for voice disguise.
