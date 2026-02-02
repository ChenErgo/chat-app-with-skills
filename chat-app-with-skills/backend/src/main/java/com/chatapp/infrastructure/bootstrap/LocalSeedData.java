package com.chatapp.infrastructure.bootstrap;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.domain.entity.User;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
@Profile("local")
public class LocalSeedData implements CommandLineRunner {
  private final UserMapper userMapper;
  private final UserProfileMapper userProfileMapper;
  private final PasswordEncoder passwordEncoder;

  public LocalSeedData(
      UserMapper userMapper,
      UserProfileMapper userProfileMapper,
      PasswordEncoder passwordEncoder) {
    this.userMapper = userMapper;
    this.userProfileMapper = userProfileMapper;
    this.passwordEncoder = passwordEncoder;
  }

  @Override
  public void run(String... args) {
    String account = "chenergoudoge@icloud.com";
    User existing = userMapper.selectOne(
        new LambdaQueryWrapper<User>()
            .eq(User::getAccount, account)
            .or()
            .eq(User::getEmail, account));
    if (existing != null) return;

    User user = new User();
    user.setAccount(account);
    user.setEmail(account);
    user.setPasswordHash(passwordEncoder.encode("123456"));
    user.setStatus(1);
    userMapper.insert(user);

    UserProfile profile = new UserProfile();
    profile.setUserId(user.getId());
    userProfileMapper.insert(profile);
  }
}
