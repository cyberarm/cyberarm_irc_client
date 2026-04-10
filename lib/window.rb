module CyberarmIRCClient
  class Window < CyberarmEngine::Window
    def setup
      self.caption = "Cyberarm's IRC Client v0.0.0"
      self.show_cursor = true

      push_state(Interface)
    end
  end

  class Interface < CyberarmEngine::GuiState
    PADDING = 8
    BORDER_COLOR = 0xff_444444
    BORDER_THICKNESS = 2

    TIMESTAMP_COLOR = 0xff_888866

    ROLE_OP_COLOR = 0xff_aa0000
    ROLE_CHANOP_COLOR = 0xff_ffff00
    ROLE_VOICE_COLOR = 0xff_ffffff
    ROLE_AFK_OR_NONE_COLOR = 0xff_444444

    ROLES = {
      op: ROLE_OP_COLOR,
      chanop: ROLE_CHANOP_COLOR,
      voice: ROLE_VOICE_COLOR,
      afk_or_none: ROLE_AFK_OR_NONE_COLOR
    }

    Message = Data.define(:timestamp, :author, :message)
    Peer = Data.define(:username, :role)

    def setup
      @messages = Array.new(100) { Message.new(timestamp: Time.now.utc, author: Faker::Internet.username, message: Faker::Lorem.paragraphs) }
      @peers = Array.new(25) { Peer.new(username: Faker::Internet.username, role: ROLES.keys.index(ROLES.keys.sample)) }

      theme({
        TextBlock: {
          text_static: true,
          font: "JetBrains Mono"
        },
        Link: {
          text_size: 22
        },
        Button: {
          background: [
            0xff_151515, 0xff_252525
          ],
          border_color: BORDER_COLOR,
          border_thickness: BORDER_THICKNESS
        }
      })

      # primary container
      flow(width: 1.0, height: 1.0, background: 0xff_111111) do # 0xff_111111
        background [
          0xff_241f31,
          0xff_241f31,
          0xff_000000,
          0xff_000000
        ]

        # server list
        stack(width: 96, height: 1.0, padding: PADDING, border_thickness_right: BORDER_THICKNESS, border_color_right: BORDER_COLOR, scroll: true) do
          button get_image("./assets/ui_icons/home.png"), image_width: 1.0, height: 96 - 16, tip: "Direct messages and alerts"

          10.times do
            server_name = Faker::Internet.username
             b = button "#{server_name[0]}#{server_name[-1]}".upcase, text_size: 72, width: 1.0, height: 96 - 16, border_color: rand >= 0.5 ? BORDER_COLOR : 0xff_257733, tip: server_name
             b.subscribe(:released_right_mouse_button) do |e|
               puts "MENU"
             end
          end

          button get_image("./assets/ui_icons/plus.png"), image_width: 1.0, height: 96 - 16, tip: "Add IRC server"
        end

        # channel list
        stack(width: 0.25, max_width: 256, height: 1.0, border_thickness_right: BORDER_THICKNESS, border_color_right: BORDER_COLOR) do
          title "SERVER NAME", border_thickness_bottom: BORDER_THICKNESS, border_color_bottom: BORDER_COLOR, width: 1.0, text_align: :center, padding_top: PADDING
          tagline "Channel List", border_thickness_bottom: BORDER_THICKNESS, border_color_bottom: BORDER_COLOR, width: 1.0, text_align: :center, padding_top: PADDING
          stack(width: 1.0, fill: true, padding: PADDING, scroll: true) do
            100.times do
              link "##{Faker::Internet.username}", color: 0xff_ffffff
            end
          end
        end

        # chat container
        stack(fill: true, height: 1.0, border_thickness_right: BORDER_THICKNESS, border_color_right: BORDER_COLOR) do
          # channel topic
          stack(width: 1.0, max_height: 128, border_thickness_bottom: BORDER_THICKNESS, border_color_bottom: BORDER_COLOR, padding: PADDING) do
            caption "#channel-name", width: 1.0, text_align: :center
            para Faker::Lorem.paragraph
          end

          # chat history
          stack(width: 1.0, fill: true, padding: PADDING, scroll: true) do
            @messages.each do |message|
              stack(width: 1.0, margin_top: PADDING) do
                flow(width: 1.0) do
                  link message.author, color: Gosu::Color::YELLOW, text_size: 22
                  para message.timestamp.strftime('%Y-%m-%d %H:%M:%S'), color: TIMESTAMP_COLOR, height: 1.0, text_v_align: :bottom, margin_left: PADDING
                end

                message.message.each do |msg|
                  para msg, margin_left: 16, width: 1.0, hover: { background: 0x11_ffffff }, active: { background: 0x11_ffffff }
                end
              end
            end
          end

          # message entry
          flow(width: 1.0, border_thickness_top: BORDER_THICKNESS, border_color_top: BORDER_COLOR, padding: PADDING) do
            edit_line "", text_size: 18, fill: true, height: 18
            button get_image("./assets/ui_icons/right.png"), image_width: 18, tip: "Press <ENTER> to send", width: 18, height: 18
          end
        end

        # user list
        stack(width: 0.25, max_width: 256, height: 1.0) do
          caption "Peer List (#{@peers.size})", border_thickness_bottom: BORDER_THICKNESS, border_color_bottom: BORDER_COLOR, width: 1.0, text_align: :center, padding_top: PADDING
          stack(width: 1.0, fill: true, padding: PADDING, scroll: true) do
            @peers.sort_by(&:role).each do |peer|
              link peer.username, color: ROLES[ROLES.keys[peer.role]]
            end
          end
        end
      end
    end
  end
end
