# Wave 8 Subtitle Evidence

Wave 8 requires actual rendered observation for SRT, WebVTT, ASS/SSA, and embedded subtitle tracks where supported. Track metadata or package support is not sufficient.

No Android or other target application runtime was available, and no authorized real stream or safe local subtitle-rendering fixture was exercised through the actual SamoTech IPTV Player UI. The existing native media probe captured track metadata but did not provide a rendered subtitle observation. Subtitle rendering is therefore **NOT_VERIFIED**.

The next authorized target run must select each available subtitle track through the real player UI, capture the rendered result, record language/format/selection, and classify unsupported formats separately from unavailable test input. No subtitle implementation or backend change is justified by the present evidence.
