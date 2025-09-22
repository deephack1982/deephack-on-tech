---
layout: page
title: Posts
---

<ul>
  <% collections.posts.each do |post| %>
    <li>
      <a href="<%= post.relative_url %>"><%= post.data.title %></a>
    </li>
  <% end %>
</ul>

There will be more to see here in time. Stay tuned and if you would like to follow me you can find my BlueSky profile [here](https://bsky.app/profile/deephackontech.bsky.social)
{:style="text-align:center"}
