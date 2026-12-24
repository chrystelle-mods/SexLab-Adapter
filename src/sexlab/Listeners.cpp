#include "sexlab/Listeners.h"

namespace Listeners
{
    namespace
    {
        using ObjectPtr = RE::BSTSmartPointer<RE::BSScript::Object>;

        struct Events
        {
            bool registers{ false };
            bool scene{ false };
            bool actor{ false };

            void Add(const Events& a_other)
            {
                registers |= a_other.registers;
                scene |= a_other.scene;
                actor |= a_other.actor;
            }
        };

        struct Match
        {
            ObjectPtr object;
            std::string script;
        };

        constexpr std::array kSceneEvents{ "OrgasmStart", "HookOrgasmStart" };

        std::unordered_map<RE::BSFixedString, Events> known;  // only the running scan touches it
        std::unordered_set<std::string> reported;             // main thread
        std::atomic<bool> running{ false };
        std::atomic<bool> again{ false };

        class PexReader
        {
        public:
            explicit PexReader(std::vector<char> a_data) : data(std::move(a_data)) {}

            std::uint16_t Short()
            {
                Need(2);
                const auto high = static_cast<std::uint8_t>(data[pos]);
                const auto low = static_cast<std::uint8_t>(data[pos + 1]);
                pos += 2;
                return static_cast<std::uint16_t>(high << 8 | low);
            }

            std::string_view String()
            {
                const auto size = Short();
                Need(size);
                const std::string_view out{ data.data() + pos, size };
                pos += size;
                return out;
            }

            void Skip(std::size_t a_size)
            {
                Need(a_size);
                pos += a_size;
            }

        private:
            void Need(std::size_t a_size) const
            {
                if (data.size() - pos < a_size) {
                    throw std::runtime_error("unexpected end of file");
                }
            }

            std::vector<char> data;
            std::size_t pos{ 0 };
        };

        bool Same(std::string_view a_left, std::string_view a_right)
        {
            return a_left.size() == a_right.size() && _strnicmp(a_left.data(), a_right.data(), a_left.size()) == 0;
        }

        std::optional<Events> ReadScript(const char* a_name)
        {
            Events out;
            RE::BSResourceNiBinaryStream file{ std::format("scripts\\{}.pex", a_name) };
            if (!file.good() || !file.stream) {
                return std::nullopt;
            }
            std::vector<char> data(file.stream->totalSize);
            if (data.empty() || !file.read(data.data(), static_cast<std::uint32_t>(data.size()))) {
                return std::nullopt;
            }
            try {
                PexReader pex{ std::move(data) };
                if (pex.Short() != 0xFA57 || pex.Short() != 0xC0DE) {
                    return std::nullopt;
                }
                pex.Skip(12);  // version, game, compile time
                for (int i = 0; i < 3; ++i) {
                    pex.String();  // source, user, machine
                }
                for (auto left = pex.Short(); left > 0; --left) {
                    const auto text = pex.String();
                    out.registers |= Same(text, "RegisterForModEvent");
                    out.scene |= std::ranges::any_of(kSceneEvents, [&](const char* a_event) { return Same(text, a_event); });
                    out.actor |= Same(text, "SexLabOrgasm") || Same(text, "SexLabOrgasmSeparate");
                }
            } catch (const std::exception& e) {
                logger::warn("Can't read {}.pex: {}", a_name, e.what());
                return std::nullopt;
            }
            return out;
        }

        template <class F>
        void ForEachHandle(F&& a_visit)
        {
            auto* vm = RE::BSScript::Internal::VirtualMachine::GetSingleton();
            if (!vm) {
                return;
            }
            RE::BSSpinLockGuard guard{ vm->attachedScriptsLock };
            for (auto& entry : vm->attachedScripts) {
                a_visit(entry.second);
            }
        }

        std::size_t ReadNewScripts()  // returns how many it couldn't read
        {
            std::unordered_set<RE::BSFixedString> unread;
            ForEachHandle([&](auto& a_scripts) {
                for (auto& script : a_scripts) {
                    for (auto* type = script ? script->GetTypeInfo() : nullptr; type; type = type->GetParent()) {
                        if (known.contains(type->name) || !unread.insert(type->name).second) {
                            break;
                        }
                    }
                }
            });
            std::size_t failed = 0;
            for (const auto& name : unread) {
                const auto events = ReadScript(name.c_str());
                failed += events ? 0 : 1;
                known.emplace(name, events.value_or(Events{}));
            }
            return failed;
        }

        std::vector<Match> FindDuplicates()
        {
            std::vector<Match> out;
            ForEachHandle([&](auto& a_scripts) {
                RE::BSScript::Object* found = nullptr;
                for (auto& script : a_scripts) {
                    Events events;
                    for (auto* type = script ? script->GetTypeInfo() : nullptr; type; type = type->GetParent()) {
                        if (const auto it = known.find(type->name); it != known.end()) {
                            events.Add(it->second);
                        }
                    }
                    if (!events.registers || !events.scene) {
                        continue;
                    }
                    // SKSE registers the form or alias, not the script, so one that needs OrgasmStart keeps it for all.
                    if (!events.actor) {
                        return;
                    }
                    found = script.get();
                }
                if (found) {
                    out.push_back({ ObjectPtr{ found }, found->GetTypeInfo()->GetName() });
                }
            });
            return out;
        }

        void Stop(std::vector<Match>& a_matches)
        {
            auto* vm = RE::BSScript::Internal::VirtualMachine::GetSingleton();
            for (auto& [object, script] : a_matches) {
                if (reported.insert(script).second) {
                    logger::info("{} listens to the per-actor orgasm events, so it no longer gets OrgasmStart", script);
                }
                for (const auto* event : kSceneEvents) {
                    RE::BSTSmartPointer<RE::BSScript::IStackCallbackFunctor> callback;
                    vm->DispatchMethodCall(object, "UnregisterForModEvent", RE::MakeFunctionArguments(RE::BSFixedString{ event }), callback);
                }
            }
        }

        void Run()
        {
            do {
                again = false;
                const auto start = std::chrono::steady_clock::now();
                const auto before = known.size();
                const auto failed = ReadNewScripts();
                auto matches = FindDuplicates();
                if (known.size() != before) {
                    logger::info("Checked {} scripts for orgasm listeners ({} unreadable) in {} ms", known.size() - before, failed,
                        std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - start).count());
                }
                if (!matches.empty()) {
                    SKSE::GetTaskInterface()->AddTask([matches = std::move(matches)]() mutable { Stop(matches); });
                }
                running = false;
            } while (again && !running.exchange(true));
        }
    }

    void StopDuplicates()
    {
        again = true;
        if (!running.exchange(true)) {
            std::thread(Run).detach();
        }
    }
}
