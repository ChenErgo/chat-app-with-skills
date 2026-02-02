package com.chatapp.infrastructure.media;

import org.junit.jupiter.api.Test;

import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;

public class MediaPathBuilderTest {

  @Test
  void buildsExpectedNames() {
    MediaPathBuilder builder = new MediaPathBuilder("/data/media");
    assertEquals("orig_10.jpg", builder.originalName(10L));
    assertEquals("thumb_10.jpg", builder.thumbName(10L));
    assertEquals("crop_10.jpg", builder.cropName(10L));
  }

  @Test
  void buildDirIncludesOwner() {
    MediaPathBuilder builder = new MediaPathBuilder("/data/media");
    Path p = builder.buildDir(123L);
    assertTrue(p.toString().contains("/data/media"));
    assertTrue(p.toString().endsWith("/123"));
  }
}
