package com.chatapp.infrastructure.media;

import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;

public class MediaPathBuilder {
  private final String basePath;

  public MediaPathBuilder(String basePath) {
    this.basePath = basePath;
  }

  public Path buildDir(Long ownerId) {
    LocalDate now = LocalDate.now();
    return Paths.get(basePath, String.valueOf(now.getYear()),
        String.format("%02d", now.getMonthValue()),
        String.format("%02d", now.getDayOfMonth()),
        String.valueOf(ownerId));
  }

  public String originalName(Long mediaId) {
    return "orig_" + mediaId + ".jpg";
  }

  public String thumbName(Long mediaId) {
    return "thumb_" + mediaId + ".jpg";
  }

  public String cropName(Long mediaId) {
    return "crop_" + mediaId + ".jpg";
  }
}
