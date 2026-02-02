package com.chatapp.api.media;

import com.chatapp.api.media.dto.MediaResponse;
import com.chatapp.application.media.MediaService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import java.io.File;
import java.nio.file.Files;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/media")
public class MediaController {
  private final MediaService mediaService;

  public MediaController(MediaService mediaService) {
    this.mediaService = mediaService;
  }

  @PostMapping("/upload")
  public ApiResponse<MediaResponse> upload(@RequestParam("file") MultipartFile file) {
    Long userId = AuthContext.requireUserId();
    return ApiResponse.ok(mediaService.upload(userId, file));
  }

  @GetMapping("/{id}")
  public ApiResponse<MediaResponse> get(@PathVariable("id") Long id) {
    AuthContext.requireUserId();
    return ApiResponse.ok(mediaService.getMedia(id));
  }

  @GetMapping("/file/{id}/{variant}")
  public ResponseEntity<Resource> download(@PathVariable("id") Long id, @PathVariable("variant") String variant)
      throws Exception {
    File file = mediaService.loadFile(id, variant);
    if (file == null || !file.exists()) {
      return ResponseEntity.notFound().build();
    }
    MediaType type = MediaType.APPLICATION_OCTET_STREAM;
    try {
      String mime = Files.probeContentType(file.toPath());
      if (mime != null) {
        type = MediaType.parseMediaType(mime);
      }
    } catch (Exception ignored) {}

    return ResponseEntity.ok()
        .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + file.getName() + "\"")
        .contentType(type)
        .body(new FileSystemResource(file));
  }
}
