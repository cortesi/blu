
        declare extern type Channel with
            Messages: { Message }
            OnMessage: (message: Message) -> ()
        end

        declare extern type Message with
            Text: string
            Channel: Channel
        end
    