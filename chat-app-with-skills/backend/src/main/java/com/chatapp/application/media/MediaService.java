package com.chatapp.application.media;

import com.chatapp.api.media.dto.MediaResponse;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.domain.entity.Media;
import com.chatapp.infrastructure.mapper.MediaMapper;
import com.chatapp.infrastructure.media.MediaPathBuilder;
import com.baomidou.mybatisplus.core.toolkit.IdWorker;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import net.coobird.thumbnailator.Thumbnails;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

@Service
public class MediaService {
  private final MediaMapper mediaMapper;
  private final MediaPathBuilder pathBuilder;

  public MediaService(MediaMapper mediaMapper, @Value("${app.media.base-path}") String basePath) {
    this.mediaMapper = mediaMapper;
    this.pathBuilder = new MediaPathBuilder(basePath);
  }

  public MediaResponse upload(Long ownerId, MultipartFile file) {
    if (file == null || file.isEmpty()) {
      throw new BusinessException(ErrorCode.BAD_REQUEST);
    }
    String mime = file.getContentType();
    if (mime == null || !mime.startsWith("image/")) {
      throw new BusinessException(ErrorCode.BAD_REQUEST.getCode(), "Unsupported mime type");
    }

    Media media = new Media();
    media.setId(IdWorker.getId());
    media.setOwnerId(ownerId);
    media.setMimeType(mime);
    media.setStatus(1);

    Path dir = pathBuilder.buildDir(ownerId);
    try {
      Files.createDirectories(dir);
    } catch (IOException e) {
      throw new BusinessException(ErrorCode.INTERNAL_ERROR.getCode(), "Failed to create media directory");
    }

    Path origPath = dir.resolve(pathBuilder.originalName(media.getId()));
    try {
      file.transferTo(origPath.toFile());
    } catch (IOException e) {
      throw new BusinessException(ErrorCode.INTERNAL_ERROR.getCode(), "Failed to save original file");
    }

    File origFile = origPath.toFile();
    media.setOriginPath(origPath.toString());
    media.setOriginSize(origFile.length());

    try {
      Path thumbPath = dir.resolve(pathBuilder.thumbName(media.getId()));
      Thumbnails.of(origFile).size(200, 200).outputQuality(0.8f).toFile(thumbPath.toFile());
      media.setThumbPath(thumbPath.toString());
      media.setThumbSize(thumbPath.toFile().length());

      Path cropPath = dir.resolve(pathBuilder.cropName(media.getId()));
      Thumbnails.of(origFile)
          .sourceRegion(net.coobird.thumbnailator.geometry.Positions.CENTER, 200, 200)
          .size(200, 200)
          .outputQuality(0.85f)
          .toFile(cropPath.toFile());
      media.setCropPath(cropPath.toString());
      media.setCropSize(cropPath.toFile().length());
    } catch (Exception e) {
      // keep original, mark status
      media.setStatus(2);
    }

    mediaMapper.insert(media);

    String originalUrl = "/media/file/" + media.getId() + "/orig";
    String thumbUrl = "/media/file/" + media.getId() + "/thumb";
    String cropUrl = "/media/file/" + media.getId() + "/crop";
    return new MediaResponse(media.getId(), media.getMimeType(), originalUrl, thumbUrl, cropUrl);
  }

  public MediaResponse getMedia(Long mediaId) {
    Media media = mediaMapper.selectById(mediaId);
    if (media == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    String originalUrl = "/media/file/" + media.getId() + "/orig";
    String thumbUrl = "/media/file/" + media.getId() + "/thumb";
    String cropUrl = "/media/file/" + media.getId() + "/crop";
    return new MediaResponse(media.getId(), media.getMimeType(), originalUrl, thumbUrl, cropUrl);
  }

  public File loadFile(Long mediaId, String variant) {
    Media media = mediaMapper.selectById(mediaId);
    if (media == null) return null;
    String path;
    if ("orig".equals(variant)) {
      path = media.getOriginPath();
    } else if ("thumb".equals(variant)) {
      path = media.getThumbPath();
    } else if ("crop".equals(variant)) {
      path = media.getCropPath();
    } else {
      return null;
    }
    if (path == null) return null;
    return new File(path);
  }
}
