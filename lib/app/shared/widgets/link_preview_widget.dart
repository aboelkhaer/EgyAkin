import 'package:egy_akin/app/shared/functions/fetch_link_metadata.dart';
import 'package:egy_akin/app/utilities/trim_oldest.dart';
import 'package:metadata_fetch/metadata_fetch.dart';
import '../../../exports.dart';

/// Global cache to store fetched metadata and prevent reloading
final Map<String, Metadata?> _metadataCache = {};

/// The video id in a youtu.be, youtube.com/watch, /shorts, /embed or /live
/// link, else null.
String? youTubeVideoId(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return null;
  final host = uri.host.toLowerCase().replaceFirst('www.', '');
  final id = RegExp(r'^[A-Za-z0-9_-]{11}$');
  String? pick(String? v) => v != null && id.hasMatch(v) ? v : null;
  if (host == 'youtu.be') {
    return uri.pathSegments.isEmpty ? null : pick(uri.pathSegments.first);
  }
  if (host == 'youtube.com' || host == 'm.youtube.com') {
    final seg = uri.pathSegments;
    if (seg.length >= 2 && {'shorts', 'embed', 'live'}.contains(seg.first)) {
      return pick(seg[1]);
    }
    return pick(uri.queryParameters['v']);
  }
  return null;
}

class LinkPreviewWidget extends StatefulWidget {
  final String url;
  const LinkPreviewWidget({super.key, required this.url});

  @override
  _LinkPreviewWidgetState createState() => _LinkPreviewWidgetState();
}

class _LinkPreviewWidgetState extends State<LinkPreviewWidget>
    with AutomaticKeepAliveClientMixin {
  static const double _ogImageHeight = 150;
  static const double _tikTokImageHeight = 300;
  /// Reserved height while loading so ListView items don't grow/shrink and
  /// fight upward scrolls in Feeds (shimmer was 88px → loaded ~250px).
  static const double _loadingCardHeight = 250;

  String? _title;
  String? _description;
  String? _imageUrl;
  bool _isPdf = false;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isTikTok = false;
  bool _imageFailed = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _hydrateFromCacheOrFetch();
  }

  void _hydrateFromCacheOrFetch() {
    if (_metadataCache.containsKey(widget.url)) {
      final metadata = _metadataCache[widget.url];
      if (metadata != null && _hasValidMetadata(metadata)) {
        _applyMetadataFields(metadata);
        _isLoading = false;
      } else if (metadata != null) {
        _applyFallbackFields();
        _isLoading = false;
      } else {
        _hasError = true;
        _isLoading = false;
      }
      return;
    }
    _fetchMetadata();
  }

  void _applyMetadataFields(Metadata metadata) {
    _title = (metadata.title != null &&
            metadata.title!.trim().isNotEmpty &&
            metadata.title!.trim().toLowerCase() != 'null')
        ? metadata.title!.trim()
        : null;

    _description = (metadata.description != null &&
            metadata.description!.trim().isNotEmpty &&
            metadata.description!.trim().toLowerCase() != 'null')
        ? metadata.description!.trim()
        : null;

    _imageUrl = (metadata.image != null &&
            metadata.image!.trim().isNotEmpty &&
            metadata.image!.trim().toLowerCase() != 'null')
        ? metadata.image!.trim()
        : null;
  }

  Future<void> _fetchMetadata() async {
    // Validate URL format first
    if (!_isValidUrl(widget.url)) {
      _setFallbackMetadata();
      return;
    }

    if (_isTikTokUrl(widget.url)) {
      _isTikTok = true;
      await _handleTikTokUrl(widget.url);
      return;
    }

    if (_isGoogleDriveUrl(widget.url)) {
      _handleGoogleDriveUrl(widget.url);
      return;
    }

    try {
      final metadata = await fetchLinkMetadata(widget.url);
      _metadataCache[widget.url] = metadata;
      trimOldest(_metadataCache, 200);

      if (metadata != null && _hasValidMetadata(metadata)) {
        _setMetadata(metadata);
      } else {
        // Try to extract basic info from URL for fallback
        _setFallbackMetadata();
      }
    } catch (e) {
      _setFallbackMetadata();
    }
  }

  bool _hasValidMetadata(Metadata metadata) {
    // Check if we have meaningful content - at least a title or description
    // Image alone is not enough for a meaningful preview
    final hasTitle =
        metadata.title != null && metadata.title!.trim().isNotEmpty;
    final hasDescription =
        metadata.description != null && metadata.description!.trim().isNotEmpty;

    // We need at least a title or description to show a meaningful preview
    // Also check that the values are not just "null" strings
    final titleIsValid =
        hasTitle && metadata.title!.trim().toLowerCase() != 'null';
    final descriptionIsValid =
        hasDescription && metadata.description!.trim().toLowerCase() != 'null';

    return titleIsValid || descriptionIsValid;
  }

  Future<void> _handleTikTokUrl(String url) async {
    try {
      // Extract TikTok video ID
      final videoId = _extractTikTokVideoId(url);
      if (videoId == null) {
        _setError();
        return;
      }

      // Get TikTok metadata
      final metadata = await fetchLinkMetadata(url);

      // TikTok thumbnail URL pattern
      _imageUrl = 'https://www.tiktok.com/api/img/?itemId=$videoId';

      if (mounted) {
        setState(() {
          // Only set title if it's not null, not empty, and not "null" string
          _title = (metadata?.title != null &&
                  metadata!.title!.trim().isNotEmpty &&
                  metadata.title!.trim().toLowerCase() != 'null')
              ? metadata.title!.trim()
              : 'TikTok Video';

          // Only set description if it's not null, not empty, and not "null" string
          _description = (metadata?.description != null &&
                  metadata!.description!.trim().isNotEmpty &&
                  metadata.description!.trim().toLowerCase() != 'null')
              ? metadata.description!.trim()
              : 'Watch on TikTok';

          _isLoading = false;
        });
      }
    } catch (e) {
      _setError();
    }
  }

  void _handleGoogleDriveUrl(String url) {
    final fileId = _extractGoogleDriveFileId(url);
    if (fileId == null) {
      _setError();
      return;
    }

    _imageUrl = 'https://drive.google.com/thumbnail?id=$fileId';
    _title = 'Google Drive File';
    _description = 'Click to view the file.';

    if (url.contains('export=download') || url.endsWith('.pdf')) {
      _isPdf = true;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _setMetadata(Metadata metadata) {
    if (!mounted) return;
    setState(() {
      _applyMetadataFields(metadata);
      _isLoading = false;
    });
  }

  void _applyFallbackFields() {
    String fallbackTitle = 'Link';
    try {
      final uri = Uri.tryParse(widget.url);
      if (uri != null && uri.host.isNotEmpty) {
        String domain = uri.host.replaceAll('www.', '');
        if (domain.contains('mayoclinic')) {
          fallbackTitle = 'Mayo Clinic';
        } else if (domain.contains('webmd')) {
          fallbackTitle = 'WebMD';
        } else if (domain.contains('healthline')) {
          fallbackTitle = 'Healthline';
        } else if (domain.contains('medlineplus')) {
          fallbackTitle = 'MedlinePlus';
        } else {
          fallbackTitle = domain.split('.').first;
          if (fallbackTitle.isNotEmpty) {
            fallbackTitle =
                fallbackTitle[0].toUpperCase() + fallbackTitle.substring(1);
          }
        }
      } else if (widget.url.startsWith('file://')) {
        fallbackTitle = 'Local File';
      } else if (widget.url.startsWith('data:')) {
        fallbackTitle = 'Data URL';
      } else if (widget.url.startsWith('mailto:')) {
        fallbackTitle = 'Email';
      } else if (widget.url.startsWith('tel:')) {
        fallbackTitle = 'Phone';
      }
    } catch (_) {
      fallbackTitle = 'Link';
    }
    _title = fallbackTitle;
    _description = 'Click to view the full article';
    _imageUrl = null;
    // The browser cannot read other sites' pages (CORS), so on web a YouTube
    // link still gets its thumbnail, which a plain image request allows.
    final videoId = youTubeVideoId(widget.url);
    if (videoId != null) {
      _title = 'YouTube video';
      _description = 'Watch on YouTube';
      _imageUrl = 'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
    }
  }

  void _setError() {
    if (mounted) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _setFallbackMetadata() {
    if (!mounted) return;
    setState(() {
      _applyFallbackFields();
      _isLoading = false;
    });
  }

  void _openUrl() async {
    try {
      final Uri url = Uri.parse(widget.url);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not open link'))),
        );
      }
    } catch (e) {
      // Handle invalid URI format
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Could not open link'))),
      );
    }
  }

  bool _isGoogleDriveUrl(String url) {
    return url.contains('drive.google.com');
  }

  bool _isTikTokUrl(String url) {
    return url.contains('tiktok.com') &&
        (url.contains('/video/') || url.contains('/v/'));
  }

  String? _extractGoogleDriveFileId(String url) {
    RegExp regex = RegExp(r'/d/([a-zA-Z0-9_-]+)|id=([a-zA-Z0-9_-]+)');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? match?.group(2);
  }

  String? _extractTikTokVideoId(String url) {
    RegExp regex = RegExp(r'/video/(\d+)');
    final match = regex.firstMatch(url);
    return match?.group(1);
  }

  bool _isValidUrl(String url) {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;

      // Check for valid schemes
      final validSchemes = [
        'http',
        'https',
        'ftp',
        'file',
        'data',
        'mailto',
        'tel'
      ];
      if (!validSchemes.contains(uri.scheme)) return false;

      // For file URIs, check if they have a proper path
      if (uri.scheme == 'file' && (uri.path.isEmpty || uri.path == '/'))
        return false;

      // For http/https, check if they have a host
      if ((uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isEmpty)
        return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        return GestureDetector(
          onTap: _openUrl,
          child: Card(
            elevation: 5,
            color: isDarkMode ? AppColors.darkCardBG : Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _isLoading
                  ? _buildShimmer(isDarkMode)
                  : _hasError
                      ? _buildLinkOnly(isDarkMode)
                      : _buildPreview(isDarkMode),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmer(bool isDarkMode) {
    return Shimmer.fromColors(
      baseColor: isDarkMode ? AppColors.darkBorder : Colors.grey[300]!,
      highlightColor: isDarkMode ? AppColors.darkCardBG : Colors.grey[100]!,
      child: Container(
        height: _loadingCardHeight,
        width: double.infinity,
        color: isDarkMode ? AppColors.darkCardBG : Colors.white,
      ),
    );
  }

  String _hostLabel() {
    try {
      final host = Uri.tryParse(widget.url)?.host ?? '';
      if (host.isEmpty) return widget.url;
      return host.startsWith('www.') ? host.substring(4) : host;
    } catch (_) {
      return widget.url;
    }
  }

  Widget _buildLinkOnly(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: isDarkMode ? AppColors.darkBorder : Colors.grey[100],
      child: Row(
        children: [
          Icon(Icons.link, color: isDarkMode ? AppColors.darkPrimaryText : AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Link'),
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkDescription
                        : Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.url,
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkPrimaryText : AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Tap to open'),
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkDescription
                        : Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.open_in_new, color: isDarkMode ? AppColors.darkPrimaryText : AppColors.primary, size: 20),
        ],
      ),
    );
  }

  Widget _buildMetaBlock(bool isDarkMode) {
    final hasTitle = _title != null && _title!.trim().isNotEmpty;
    final hasDescription =
        _description != null && _description!.trim().isNotEmpty;
    final host = _hostLabel();
    final titleColor = isDarkMode ? AppColors.darkTitle : Colors.black;
    final descColor =
        isDarkMode ? AppColors.darkDescription : Colors.grey[700];
    final hostColor =
        isDarkMode ? AppColors.darkDescription : Colors.grey[600];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: isDarkMode ? AppColors.darkBorder : Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle)
            Text(
              _title!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: titleColor,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          if (hasTitle && hasDescription) const SizedBox(height: 6),
          if (hasDescription)
            Text(
              context.tr(_description!),
              style: TextStyle(
                fontSize: 13,
                color: descColor,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.link_rounded, size: 14, color: hostColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  host,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: hostColor,
                  ),
                ),
              ),
            ],
          ),
          if (_isTikTok)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                context.tr('Tap to watch on TikTok'),
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode
                      ? AppColors.darkPrimaryText
                      : AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPreview(bool isDarkMode) {
    // Check if we have enough content to show a meaningful preview
    final hasTitle = _title != null && _title!.trim().isNotEmpty;
    final hasDescription =
        _description != null && _description!.trim().isNotEmpty;
    final wantsImage = _imageUrl != null &&
        _imageUrl!.trim().isNotEmpty &&
        !_isPdf;
    final imageHeight = _isTikTok ? _tikTokImageHeight : _ogImageHeight;

    // If we don't have enough content, show link only
    // We need at least a title or description for a meaningful preview
    if (!hasTitle && !hasDescription) {
      return _buildLinkOnly(isDarkMode);
    }

    // Keep a fixed image slot even on load error — collapsing it mid-scroll
    // makes Feeds ListView fight upward gestures (snap / panic).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (wantsImage)
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            child: SizedBox(
              width: double.infinity,
              height: imageHeight,
              child: _imageFailed
                  ? ColoredBox(
                      color: isDarkMode
                          ? AppColors.darkBorder
                          : Colors.grey.shade200,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: isDarkMode
                            ? AppColors.darkDescription
                            : Colors.grey[500],
                        size: 36,
                      ),
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _imageUrl!,
                          width: double.infinity,
                          height: imageHeight,
                          fit: BoxFit.cover,
                          // Phones: not the full size some sites send.
                          cacheWidth: kIsWeb
                              ? null
                              : (MediaQuery.sizeOf(context).width *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                          errorBuilder: (context, error, stackTrace) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (!mounted || _imageFailed) return;
                              setState(() => _imageFailed = true);
                            });
                            return ColoredBox(
                              color: isDarkMode
                                  ? AppColors.darkBorder
                                  : Colors.grey.shade200,
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: isDarkMode
                                    ? AppColors.darkDescription
                                    : Colors.grey[500],
                                size: 36,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: imageHeight,
                              color: isDarkMode
                                  ? AppColors.darkBorder
                                  : Colors.grey[200],
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: isDarkMode
                                      ? AppColors.darkTitle
                                      : AppColors.primary,
                                ),
                              ),
                            );
                          },
                        ),
                        if (_isTikTok)
                          const Align(
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.play_circle_filled,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        _buildMetaBlock(isDarkMode),
      ],
    );
  }
}
