package com.chatapp.api.group;

import com.chatapp.api.group.dto.AddGroupMembersRequest;
import com.chatapp.api.group.dto.CreateGroupRequest;
import com.chatapp.api.group.dto.GroupDto;
import com.chatapp.api.group.dto.GroupMemberDto;
import com.chatapp.api.group.dto.UpdateGroupRequest;
import com.chatapp.application.group.GroupService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import jakarta.validation.Valid;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/groups")
public class GroupController {
  private final GroupService groupService;

  public GroupController(GroupService groupService) {
    this.groupService = groupService;
  }

  @PostMapping
  public ApiResponse<Long> create(@Valid @RequestBody CreateGroupRequest req) {
    Long userId = AuthContext.requireUserId();
    Long groupId = groupService.createGroup(userId, req.getName(), req.getAvatarMediaId(), req.getMemberIds());
    return ApiResponse.ok(groupId);
  }

  @PatchMapping("/{id}")
  public ApiResponse<Map<String, Object>> update(
      @PathVariable("id") Long groupId,
      @RequestBody UpdateGroupRequest req) {
    Long userId = AuthContext.requireUserId();
    groupService.updateGroup(groupId, userId, req.getName(), req.getAvatarMediaId(), req.getNotice());
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @PostMapping("/{id}/members")
  public ApiResponse<Map<String, Object>> addMembers(
      @PathVariable("id") Long groupId,
      @Valid @RequestBody AddGroupMembersRequest req) {
    Long userId = AuthContext.requireUserId();
    groupService.addMembers(groupId, userId, req.getUserIds());
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @DeleteMapping("/{id}/members/{userId}")
  public ApiResponse<Map<String, Object>> removeMember(
      @PathVariable("id") Long groupId,
      @PathVariable("userId") Long memberId) {
    Long userId = AuthContext.requireUserId();
    groupService.removeMember(groupId, userId, memberId);
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @GetMapping("/{id}/members")
  public ApiResponse<List<GroupMemberDto>> members(@PathVariable("id") Long groupId) {
    AuthContext.requireUserId();
    var list = groupService.listMembers(groupId);
    var res = new java.util.ArrayList<GroupMemberDto>();
    var fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    for (var m : list) {
      GroupMemberDto dto = new GroupMemberDto();
      dto.setUserId(m.getUserId());
      dto.setRole(m.getRole());
      dto.setJoinAt(m.getJoinAt() == null ? null : m.getJoinAt().format(fmt));
      res.add(dto);
    }
    return ApiResponse.ok(res);
  }

  @GetMapping("/{id}")
  public ApiResponse<GroupDto> get(@PathVariable("id") Long groupId) {
    AuthContext.requireUserId();
    var group = groupService.getGroup(groupId);
    if (group == null) {
      return ApiResponse.ok(null);
    }
    GroupDto dto = new GroupDto();
    dto.setId(group.getId());
    dto.setOwnerId(group.getOwnerId());
    dto.setName(group.getName());
    dto.setAvatarMediaId(group.getAvatarMediaId());
    dto.setNotice(group.getNotice());
    dto.setMaxMembers(group.getMaxMembers());
    return ApiResponse.ok(dto);
  }
}
