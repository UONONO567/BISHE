package com.jingjie.dto;

import lombok.Data;

@Data
public class RegisterDTO {
    private String username;
    private String password;
    private String nickname;
    private String phone;
    private String email;
    private String shopName;
    private String shopDesc;
}
