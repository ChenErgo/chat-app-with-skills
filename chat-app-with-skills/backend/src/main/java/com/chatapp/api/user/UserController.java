package com.chatapp.api.user;

import com.chatapp.api.user.dto.UpdateProfileRequest;
import com.chatapp.api.user.dto.UserProfileDto;
import com.chatapp.application.user.UserService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/users")
public class UserController {
  private final UserService userService;

  public UserController(UserService userService) {
    this.userService = userService;
  }

  @GetMapping("/me")
  public ApiResponse<UserProfileDto> me() {
    Long userId = AuthContext.requireUserId();
    return ApiResponse.ok(userService.getProfile(userId));
  }

  @PatchMapping("/me")
  public ApiResponse<UserProfileDto> update(@Valid @RequestBody UpdateProfileRequest req) {
    Long userId = AuthContext.requireUserId();
    return ApiResponse.ok(userService.updateProfile(userId, req));
  }

  @GetMapping("/{id}")
  public ApiResponse<UserProfileDto> get(@PathVariable("id") Long id) {
    return ApiResponse.ok(userService.getProfile(id));
  }
}
