package com.chatapp.api.media.dto;

public class MediaResponse {
  private Long mediaId;
  private String mimeType;
  private String originalUrl;
  private String thumbUrl;
  private String cropUrl;

  public MediaResponse() {}

  public MediaResponse(Long mediaId, String mimeType, String originalUrl, String thumbUrl, String cropUrl) {
    this.mediaId = mediaId;
    this.mimeType = mimeType;
    this.originalUrl = originalUrl;
    this.thumbUrl = thumbUrl;
    this.cropUrl = cropUrl;
  }

  public Long getMediaId() {
    return mediaId;
  }

  public void setMediaId(Long mediaId) {
    this.mediaId = mediaId;
  }

  public String getMimeType() {
    return mimeType;
  }

  public void setMimeType(String mimeType) {
    this.mimeType = mimeType;
  }

  public String getOriginalUrl() {
    return originalUrl;
  }

  public void setOriginalUrl(String originalUrl) {
    this.originalUrl = originalUrl;
  }

  public String getThumbUrl() {
    return thumbUrl;
  }

  public void setThumbUrl(String thumbUrl) {
    this.thumbUrl = thumbUrl;
  }

  public String getCropUrl() {
    return cropUrl;
  }

  public void setCropUrl(String cropUrl) {
    this.cropUrl = cropUrl;
  }
}
